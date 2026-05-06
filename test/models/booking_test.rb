require "test_helper"

class BookingTest < ActiveSupport::TestCase
  test "auto-generates a confirmation_code on create" do
    booking = Booking.create!(flight: flights(:sfo_to_nyc))
    assert_match(/\A[A-Z0-9]{6}\z/, booking.confirmation_code)
  end

  test "preserves a confirmation_code that is set explicitly" do
    booking = Booking.create!(flight: flights(:sfo_to_nyc), confirmation_code: "EXPLICIT")
    assert_equal "EXPLICIT", booking.confirmation_code
  end

  test "confirmation_code must be unique" do
    Booking.create!(flight: flights(:sfo_to_nyc), confirmation_code: "DUPLICATE")
    duplicate = Booking.new(flight: flights(:nyc_to_sfo), confirmation_code: "DUPLICATE")
    assert_not duplicate.valid?
  end

  test "destroying a booking destroys its passengers" do
    booking = bookings(:one)
    assert_difference "Passenger.count", -booking.passengers.count do
      booking.destroy
    end
  end

  test "has many passengers" do
    assert_equal 2, bookings(:one).passengers.count
  end
end
