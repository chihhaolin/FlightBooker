require "test_helper"

# Browser-less end-to-end smoke test that strings together every
# step of the booking flow: search form → results → passenger form
# → create → confirmation. Cheaper than the system test (no browser
# spinning up) but covers the same path through the routes.
class BookingFlowIntegrationTest < ActionDispatch::IntegrationTest
  test "happy path from search to confirmation" do
    # 1. Homepage renders the search form.
    get root_path
    assert_response :success
    assert_select "form[action=?][method=?]", flights_path, "get"

    # 2. Search returns the matching flight with a radio button
    #    pointing at /bookings/new.
    flight = flights(:sfo_to_nyc)
    get flights_path, params: {
      departure_code: "SFO",
      arrival_code: "NYC",
      date: "2026-06-01",
      num_tickets: "2"
    }
    assert_response :success
    assert_select "h2", text: "Available Flights"
    assert_select "form[action=?][method=?]", new_booking_path, "get"
    assert_select "input[type=radio][name=flight_id][value=?]", flight.id.to_s
    assert_select "input[type=hidden][name=num_tickets][value=?]", "2"

    # 3. Passenger form generates the correct number of nested fieldsets.
    get new_booking_path, params: { flight_id: flight.id, num_tickets: "2" }
    assert_response :success
    assert_select "input[type=text][name=?]",  "booking[passengers_attributes][0][name]"
    assert_select "input[type=email][name=?]", "booking[passengers_attributes][0][email]"
    assert_select "input[type=text][name=?]",  "booking[passengers_attributes][1][name]"
    assert_select "input[type=email][name=?]", "booking[passengers_attributes][1][email]"

    # 4. Create booking with both passengers; expect counts to bump
    #    and a redirect to the show page using confirmation_code.
    assert_difference -> { Booking.count } => 1, -> { Passenger.count } => 2 do
      post bookings_path, params: {
        booking: {
          flight_id: flight.id,
          passengers_attributes: [
            { name: "Alice", email: "alice@example.com" },
            { name: "Bob",   email: "bob@example.com" }
          ]
        }
      }
    end

    booking = Booking.last
    assert_redirected_to booking_path(booking)
    assert_equal booking.confirmation_code, booking.to_param
    follow_redirect!

    # 5. Confirmation page shows everything.
    assert_response :success
    assert_select "h1", text: /Booking Confirmed/
    assert_match booking.confirmation_code, response.body
    assert_match flight.departure_airport.code, response.body
    assert_match flight.arrival_airport.code, response.body
    assert_match "Alice", response.body
    assert_match "alice@example.com", response.body
    assert_match "Bob", response.body
    assert_match "bob@example.com", response.body
  end
end
