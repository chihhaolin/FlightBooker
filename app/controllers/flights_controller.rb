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
    @num_tickets = params[:num_tickets]

    @search_submitted = search_submitted?
    return unless @search_submitted

    @search_results = Flight.search(
      departure_code: params[:departure_code],
      arrival_code: params[:arrival_code],
      date: params[:date]
    )
  end

  private

  def search_submitted?
    [ :departure_code, :arrival_code, :date ].all? { |k| params[k].present? }
  end
end
