class Flight < ApplicationRecord
  belongs_to :departure_airport, class_name: "Airport"
  belongs_to :arrival_airport,   class_name: "Airport"

  validates :start_time, presence: true
  validates :duration, presence: true, numericality: { greater_than: 0 }

  def self.search(departure_code:, arrival_code:, date:)
    return none if departure_code.blank? || arrival_code.blank? || date.blank?

    parsed_date = begin
      Date.parse(date.to_s)
    rescue ArgumentError, TypeError
      nil
    end
    return none unless parsed_date

    dep = Airport.find_by(code: departure_code)
    arr = Airport.find_by(code: arrival_code)
    return none unless dep && arr

    range = parsed_date.in_time_zone.beginning_of_day..parsed_date.in_time_zone.end_of_day

    where(departure_airport: dep, arrival_airport: arr, start_time: range)
      .order(:start_time)
  end
end
