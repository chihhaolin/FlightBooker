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
end
