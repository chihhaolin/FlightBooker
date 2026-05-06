require "test_helper"

class AirportTest < ActiveSupport::TestCase
  test "is invalid without a code" do
    assert_not Airport.new(name: "Nowhere").valid?
  end

  test "is invalid without a name" do
    assert_not Airport.new(code: "ZZZ").valid?
  end

  test "code must be unique" do
    Airport.create!(code: "ZZZ", name: "Anywhere")
    duplicate = Airport.new(code: "ZZZ", name: "Anywhere Else")
    assert_not duplicate.valid?
  end

  test "departing_flights returns flights leaving this airport" do
    sfo = airports(:sfo)
    assert_includes sfo.departing_flights, flights(:sfo_to_nyc)
    assert_includes sfo.departing_flights, flights(:sfo_to_lax)
    assert_not_includes sfo.departing_flights, flights(:nyc_to_sfo)
  end

  test "arriving_flights returns flights arriving at this airport" do
    sfo = airports(:sfo)
    assert_includes sfo.arriving_flights, flights(:nyc_to_sfo)
    assert_not_includes sfo.arriving_flights, flights(:sfo_to_nyc)
  end
end
