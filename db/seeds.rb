# Idempotent seed: 4 airports, ~21 flights across 5 dates.
# Run with `bin/rails db:seed:replant` to wipe and reseed.

airport_data = [
  { code: "SFO", name: "San Francisco" },
  { code: "NYC", name: "New York" },
  { code: "LAX", name: "Los Angeles" },
  { code: "ORD", name: "Chicago" }
]

airports = airport_data.each_with_object({}) do |attrs, h|
  h[attrs[:code]] = Airport.find_or_create_by!(code: attrs[:code]) { |a| a.name = attrs[:name] }
end

base_date = Date.current.next_month.beginning_of_month

# [day_offset, dep_code, arr_code, hour, minute, duration_minutes]
flight_specs = [
  [ 0, "SFO", "NYC",  8,  0, 330 ],
  [ 0, "SFO", "NYC", 15, 30, 330 ],
  [ 0, "NYC", "SFO",  9,  0, 360 ],
  [ 0, "LAX", "ORD",  7,  0, 240 ],
  [ 1, "SFO", "LAX",  6, 30,  90 ],
  [ 1, "LAX", "SFO", 18,  0,  95 ],
  [ 1, "NYC", "ORD", 10,  0, 150 ],
  [ 1, "ORD", "NYC", 16,  0, 145 ],
  [ 2, "SFO", "NYC",  8,  0, 330 ],
  [ 2, "NYC", "SFO", 14,  0, 360 ],
  [ 2, "LAX", "NYC",  9, 30, 320 ],
  [ 2, "ORD", "LAX",  7,  0, 250 ],
  [ 3, "SFO", "ORD", 11,  0, 270 ],
  [ 3, "ORD", "SFO", 19,  0, 280 ],
  [ 3, "NYC", "LAX",  6,  0, 360 ],
  [ 3, "LAX", "NYC", 21,  0, 320 ],
  [ 4, "SFO", "NYC",  8,  0, 330 ],
  [ 4, "NYC", "SFO", 15, 30, 360 ],
  [ 4, "LAX", "ORD", 12,  0, 240 ],
  [ 4, "ORD", "NYC", 17,  0, 145 ],
  [ 4, "SFO", "LAX", 10,  0,  90 ]
]

flight_specs.each do |day_offset, dep, arr, hour, minute, duration|
  date = base_date + day_offset
  start_time = Time.zone.local(date.year, date.month, date.day, hour, minute)
  Flight.find_or_create_by!(
    departure_airport: airports.fetch(dep),
    arrival_airport: airports.fetch(arr),
    start_time: start_time
  ) { |f| f.duration = duration }
end

unique_dates = Flight.distinct.pluck(:start_time).map(&:to_date).uniq.size
puts "Seeded #{Airport.count} airports, #{Flight.count} flights across #{unique_dates} dates."
