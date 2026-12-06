Given("{string} has weekly availability on {string} from {string} to {string}") do |name, day, start_time, end_time|
  membership = Membership.joins(:user).find_by!(users: { name: name })
  day_of_week = Date::DAYNAMES.index(day)

  raise "Unknown day: #{day}" if day_of_week.nil?

  membership.availabilities.create!(
    day_of_week: day_of_week,
    start_time: start_time,
    end_time: end_time
  )
end

Given("{string} has {string} time off on {string}") do |name, status, date|
  membership = Membership.joins(:user).find_by!(users: { name: name })

  membership.time_off_requests.create!(
    start_date: Date.iso8601(date),
    end_date: Date.iso8601(date),
    status: status
  )
end
