module AvailabilitiesHelper
  # Day choices for the form, Monday first. Values match Date#wday (0 = Sunday), as stored in day_of_week.
  def availability_day_options
    (1..7).map { |n| n % 7 }.map { |wday| [ Date::DAYNAMES[wday], wday ] }
  end

  # "Monday 9:00 AM to 5:00 PM"
  def availability_window(availability)
    "#{Date::DAYNAMES[availability.day_of_week]} " \
      "#{availability.start_time.strftime('%-I:%M %p')} to #{availability.end_time.strftime('%-I:%M %p')}"
  end
end
