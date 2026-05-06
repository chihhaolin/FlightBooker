require "test_helper"

class FlightsControllerTest < ActionDispatch::IntegrationTest
  test "GET / renders the search form" do
    get root_path
    assert_response :success
    assert_select "form[action=?][method=?]", flights_path, "get"
    assert_select "select[name=departure_code]"
    assert_select "select[name=arrival_code]"
    assert_select "select[name=num_tickets]"
    assert_select "select[name=date]"
  end

  test "GET /flights also renders the search form" do
    get flights_path
    assert_response :success
    assert_select "form[action=?][method=?]", flights_path, "get"
  end

  test "date dropdown only lists dates that have flights" do
    get root_path
    expected = Flight.distinct.pluck(:start_time).map { |t| t.in_time_zone.to_date }.uniq.map(&:iso8601)
    assert_select "select[name=date] option" do |options|
      values = options.map { |o| o["value"].to_s }.reject(&:empty?)
      assert_equal expected.sort, values.sort
    end
  end

  test "passenger dropdown lists 1 to 4" do
    get root_path
    assert_select "select[name=num_tickets] option" do |options|
      values = options.map { |o| o["value"].to_s }
      assert_equal %w[1 2 3 4], values
    end
  end

  test "preserves previous selections on resubmit" do
    get flights_path, params: { departure_code: "SFO", num_tickets: "3" }
    assert_response :success
    assert_select "select[name=departure_code] option[selected][value=?]", "SFO"
    assert_select "select[name=num_tickets] option[selected][value=?]", "3"
  end

  test "no result section without complete search params" do
    get root_path
    assert_select "h2", text: "Available Flights", count: 0
    assert_select "input[type=radio][name=flight_id]", count: 0
  end

  test "shows results with radio buttons when search matches" do
    get flights_path, params: {
      departure_code: "SFO",
      arrival_code: "NYC",
      date: "2026-06-01",
      num_tickets: "2"
    }
    assert_response :success
    assert_select "h2", text: "Available Flights"
    assert_select "form[action=?][method=?]", new_booking_path, "get"
    assert_select "input[type=radio][name=flight_id][value=?]", flights(:sfo_to_nyc).id.to_s
    assert_select "input[type=hidden][name=num_tickets][value=?]", "2"
  end

  test "shows no-results message when search has no matches" do
    get flights_path, params: {
      departure_code: "SFO",
      arrival_code: "NYC",
      date: "2026-06-15",
      num_tickets: "1"
    }
    assert_response :success
    assert_match(/No flights found/, response.body)
    assert_select "input[type=radio][name=flight_id]", count: 0
  end
end
