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

  test "search returns flights matching all criteria" do
    results = Flight.search(departure_code: "SFO", arrival_code: "NYC", date: "2026-06-01")
    assert_includes results, flights(:sfo_to_nyc)
    assert_not_includes results, flights(:nyc_to_sfo)
    assert_not_includes results, flights(:sfo_to_lax)
  end

  test "search returns empty when no flights match" do
    results = Flight.search(departure_code: "SFO", arrival_code: "NYC", date: "2026-06-15")
    assert_empty results
  end

  test "search returns empty when any param is blank" do
    assert_empty Flight.search(departure_code: "", arrival_code: "NYC", date: "2026-06-01")
    assert_empty Flight.search(departure_code: "SFO", arrival_code: nil, date: "2026-06-01")
    assert_empty Flight.search(departure_code: "SFO", arrival_code: "NYC", date: "")
  end

  test "search returns empty when date is malformed" do
    assert_empty Flight.search(departure_code: "SFO", arrival_code: "NYC", date: "not-a-date")
  end

  test "search returns empty when airport code is unknown" do
    assert_empty Flight.search(departure_code: "ZZZ", arrival_code: "NYC", date: "2026-06-01")
    assert_empty Flight.search(departure_code: "SFO", arrival_code: "ZZZ", date: "2026-06-01")
  end
end
