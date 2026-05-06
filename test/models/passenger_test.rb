require "test_helper"

class PassengerTest < ActiveSupport::TestCase
  test "is invalid without a name" do
    assert_not Passenger.new(booking: bookings(:one), email: "x@y.com").valid?
  end

  test "is invalid without an email" do
    assert_not Passenger.new(booking: bookings(:one), name: "Charlie").valid?
  end

  test "belongs to a booking" do
    assert_equal bookings(:one), passengers(:alice).booking
  end
end
