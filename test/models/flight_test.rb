require "test_helper"

class FlightTest < ActiveSupport::TestCase
  test "belongs to a departure_airport" do
    assert_equal airports(:sfo), flights(:sfo_to_nyc).departure_airport
  end

  test "belongs to an arrival_airport" do
    assert_equal airports(:nyc), flights(:sfo_to_nyc).arrival_airport
  end

  test "is invalid without a start_time" do
    flight = Flight.new(
      departure_airport: airports(:sfo),
      arrival_airport: airports(:nyc),
      duration: 120
    )
    assert_not flight.valid?
  end

  test "duration must be positive" do
    flight = Flight.new(
      departure_airport: airports(:sfo),
      arrival_airport: airports(:nyc),
      start_time: Time.zone.now,
      duration: 0
    )
    assert_not flight.valid?
  end
end
