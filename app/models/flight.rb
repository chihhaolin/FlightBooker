class Flight < ApplicationRecord
  belongs_to :departure_airport, class_name: "Airport"
  belongs_to :arrival_airport,   class_name: "Airport"

  validates :start_time, presence: true
  validates :duration, presence: true, numericality: { greater_than: 0 }
end
