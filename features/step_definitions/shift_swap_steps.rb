Given("{string} is also an employee of {string}") do |name, business_name|
  user = User.create!(name: name, email: "#{name.parameterize}@example.com",
                      password: "secret123", password_confirmation: "secret123")
  Membership.create!(user: user, business: Business.find_or_create_by!(name: business_name), role: "employee")
end

Given("{string} and {string} are employees of {string}") do |first_name, second_name, business_name|
  [ first_name, second_name ].each { |name| step %("#{name}" is also an employee of "#{business_name}") }
end

# Puts the shift in its week's schedule and publishes that week, so employees can see it.
Given("{string} has a published shift on {string} from {string} to {string}") do |name, date, from, to|
  membership = Membership.joins(:user).find_by!(users: { name: name })
  week = membership.business.schedule_weeks.find_or_create_by!(week_start: Date.parse(date).beginning_of_week(:monday))
  week.shifts.create!(membership: membership, starts_at: Time.zone.parse("#{date} #{from}"),
                      ends_at: Time.zone.parse("#{date} #{to}"))
  week.publish
end

Given("{string} has their upcoming shifts open") do |name|
  step %(I am signed in as "#{name}")
  click_link "My upcoming shifts"
end

Given("{string} has the shift offers page open") do |name|
  step %(I am signed in as "#{name}")
  click_link "Shift offers"
end

# "in another tab": the offer is saved while the page already open still shows the Offer button.
Given(/^"([^"]*)" has offered the shift on "([^"]*)"(?: in another tab)?$/) do |name, date|
  membership = Membership.joins(:user).find_by!(users: { name: name })
  shift = membership.shifts.find_by!(starts_at: Date.parse(date).all_day)
  SwapRequest.create!(shift: shift, requester: membership)
end

Given("{string} has accepted the shift on {string}") do |name, date|
  taker = Membership.joins(:user).find_by!(users: { name: name })
  swap_request = SwapRequest.offered.joins(:shift).find_by!(shifts: { starts_at: Date.parse(date).all_day })
  swap_request.accept_by(taker) || raise(swap_request.errors.full_messages.to_sentence)
end

# Another coworker wins the race while the page already open still shows the Accept button.
Given("another coworker accepts the shift on {string} first") do |date|
  business = SwapRequest.offered.first!.requester.business
  step %("Riley Coworker" is also an employee of "#{business.name}")
  step %("Riley Coworker" has accepted the shift on "#{date}")
end
