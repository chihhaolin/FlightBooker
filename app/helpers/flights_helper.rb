module FlightsHelper
  def duration_in_hours_minutes(minutes)
    h, m = minutes.divmod(60)
    return "#{m}m" if h.zero?
    return "#{h}h" if m.zero?
    "#{h}h #{m}m"
  end
end
