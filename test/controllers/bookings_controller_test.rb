require "test_helper"

class BookingsControllerTest < ActionDispatch::IntegrationTest
  test "GET /bookings/new builds N passenger fields" do
    get new_booking_path, params: { flight_id: flights(:sfo_to_nyc).id, num_tickets: 3 }
    assert_response :success
    assert_select "input[type=text][name=?]", "booking[passengers_attributes][0][name]"
    assert_select "input[type=text][name=?]", "booking[passengers_attributes][1][name]"
    assert_select "input[type=text][name=?]", "booking[passengers_attributes][2][name]"
    assert_select "input[type=text][name=?]", "booking[passengers_attributes][3][name]", count: 0
  end

  test "GET /bookings/new defaults to 1 passenger when num_tickets missing" do
    get new_booking_path, params: { flight_id: flights(:sfo_to_nyc).id }
    assert_response :success
    assert_select "input[type=text][name=?]", "booking[passengers_attributes][0][name]"
    assert_select "input[type=text][name=?]", "booking[passengers_attributes][1][name]", count: 0
  end

  test "GET /bookings/new clamps num_tickets above the limit" do
    get new_booking_path, params: { flight_id: flights(:sfo_to_nyc).id, num_tickets: 99 }
    assert_response :success
    assert_select "input[type=text][name=?]", "booking[passengers_attributes][3][name]"
    assert_select "input[type=text][name=?]", "booking[passengers_attributes][4][name]", count: 0
  end

  test "GET /bookings/new returns 404 for unknown flight_id" do
    get new_booking_path, params: { flight_id: 999_999, num_tickets: 1 }
    assert_response :not_found
  end

  test "POST /bookings creates booking and passengers, redirects to show" do
    assert_difference -> { Booking.count } => 1, -> { Passenger.count } => 2 do
      post bookings_path, params: {
        booking: {
          flight_id: flights(:sfo_to_nyc).id,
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
  end

  test "POST /bookings re-renders new with 422 on invalid input" do
    assert_no_difference [ "Booking.count", "Passenger.count" ] do
      post bookings_path, params: {
        booking: {
          flight_id: flights(:sfo_to_nyc).id,
          passengers_attributes: [
            { name: "",      email: "alice@example.com" }
          ]
        }
      }
    end
    assert_response :unprocessable_entity
    assert_select "h1", text: /Passenger Information/
  end

  test "GET /bookings/:confirmation_code shows the booking" do
    booking = bookings(:one)
    get booking_path(booking)
    assert_response :success
    assert_match booking.confirmation_code, response.body
    assert_match booking.flight.departure_airport.code, response.body
    booking.passengers.each do |passenger|
      assert_match passenger.name, response.body
      assert_match passenger.email, response.body
    end
  end

  test "GET /bookings/:unknown returns 404" do
    get booking_path("ZZZZZZ")
    assert_response :not_found
  end
end
