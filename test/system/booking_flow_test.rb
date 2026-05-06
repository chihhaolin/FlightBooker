require "application_system_test_case"

class BookingFlowSystemTest < ApplicationSystemTestCase
  # Happy path: from the homepage, search for a flight, pick one,
  # fill in 2 passengers, and land on the confirmation page with
  # the auto-generated confirmation_code in the URL.
  #
  # Anchored to fixtures (test/fixtures/flights.yml):
  #   sfo_to_nyc on 2026-06-01 is the only flight matching this search.
  test "search, select flight, fill passengers, see confirmation" do
    visit root_path
    assert_selector "h1", text: "Flight Booker"

    select "SFO — San Francisco", from: "From"
    select "NYC — New York",      from: "To"
    select "2",                   from: "Passengers"
    select "Mon, Jun 1, 2026",    from: "Date"
    click_on "Search"

    assert_text "Available Flights"
    assert_selector "input[type=radio][name=flight_id]", count: 1

    first("input[type=radio][name=flight_id]").click
    click_on "Continue"

    assert_text "Passenger Information"
    assert_text "SFO → NYC"

    fill_in "booking[passengers_attributes][0][name]",  with: "Alice"
    fill_in "booking[passengers_attributes][0][email]", with: "alice@example.com"
    fill_in "booking[passengers_attributes][1][name]",  with: "Bob"
    fill_in "booking[passengers_attributes][1][email]", with: "bob@example.com"

    click_on "Confirm Booking"

    assert_text "Booking Confirmed"
    assert_text "SFO → NYC"
    assert_text "Alice"
    assert_text "alice@example.com"
    assert_text "Bob"
    assert_text "bob@example.com"

    assert_match %r{\A/bookings/[A-Z0-9]{6}\z}, page.current_path
  end

  # Empty state: searching for a route/date combo with no matching
  # flights should show the "No flights found" message and no radio
  # buttons to pick from.
  test "no matching flights shows empty state" do
    visit root_path

    select "SFO — San Francisco", from: "From"
    select "LAX — Los Angeles",   from: "To"
    select "1",                   from: "Passengers"
    select "Mon, Jun 1, 2026",    from: "Date"
    click_on "Search"

    assert_text "No flights found"
    assert_no_selector "input[type=radio][name=flight_id]"
  end

  # Server-side validation: bypass HTML5 required to confirm the
  # Rails errors UI renders when a passenger name is blank, and that
  # no booking/passenger records leak through.
  test "blank passenger name surfaces server-side validation errors" do
    visit root_path
    select "SFO — San Francisco", from: "From"
    select "NYC — New York",      from: "To"
    select "1",                   from: "Passengers"
    select "Mon, Jun 1, 2026",    from: "Date"
    click_on "Search"

    first("input[type=radio][name=flight_id]").click
    click_on "Continue"

    fill_in "booking[passengers_attributes][0][email]", with: "noname@example.com"

    # Submit via the native form.submit() to bypass both HTML5
    # required validation and Turbo's intercept — we want to drive
    # the browser straight to the server-side failure path.
    assert_no_difference [ "Booking.count", "Passenger.count" ] do
      page.execute_script("document.querySelector('form').submit()")
      assert_text "Couldn't save your booking"
    end

    assert_text "can't be blank"
  end
end
