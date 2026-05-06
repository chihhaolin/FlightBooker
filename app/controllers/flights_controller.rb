class FlightsController < ApplicationController
  PASSENGER_OPTIONS = (1..4).to_a.freeze

  def index
    @airports = Airport.order(:code)
    @flight_dates = Flight.distinct
                          .order(:start_time)
                          .pluck(:start_time)
                          .map { |t| t.in_time_zone.to_date }
                          .uniq
    @passenger_options = PASSENGER_OPTIONS
  end
end
