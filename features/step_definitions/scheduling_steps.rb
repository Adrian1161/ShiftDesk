
When("I start a new week containing {string}") do |date|
  within("nav[aria-label='Main']") { click_link "Schedules" }
  fill_in "Week containing", with: date
  click_button "Start week"
end

When("I create a shift for {string} on {string} from {string} to {string}") do |employee_name, date, start_time, end_time|
  membership = Membership.joins(:user).find_by!(users: { name: employee_name })
  schedule_week = membership.business.schedule_weeks.first!

  visit new_business_schedule_week_shift_path(membership.business, schedule_week)

  fill_in "Date:", with: date
  fill_in "Start Time:", with: start_time
  fill_in "End Time:", with: end_time
  select employee_name, from: "Assign Employee:"
  click_button "Create Shift"
end

Then("{string} should be assigned to the shift") do |employee_name|
  shift = Shift.last
  expect(shift.membership.user.name).to eq(employee_name)
end

When("I try to open the new shift form") do
  business = Business.find_by!(name: "Walmart")
  schedule_week = business.schedule_weeks.first!

  visit new_business_schedule_week_shift_path(business, schedule_week)
end

Then("I should see a forbidden response") do
  expect(page.status_code).to eq(403)
end


Given("{string} has a shift on {string} from {string} to {string}") do |employee_name, date, start_time, end_time|
  membership = Membership.joins(:user).find_by!(users: { name: employee_name })
  schedule_week = membership.business.schedule_weeks.first!

  @shift = schedule_week.shifts.create!(
    membership: membership,
    starts_at: Time.zone.parse("#{date} #{start_time}"),
    ends_at: Time.zone.parse("#{date} #{end_time}")
  )
end

When("I edit the shift to run from {string} to {string}") do |start_time, end_time|
  visit edit_business_schedule_week_shift_path(
    @shift.schedule_week.business,
    @shift.schedule_week,
    @shift
  )

  fill_in "Date:", with: @shift.starts_at.to_date.to_s
  fill_in "Start Time:", with: start_time
  fill_in "End Time:", with: end_time
  select @shift.membership.user.name, from: "Assign Employee:"
  click_button "Update Shift"
end

Then("the shift should run from {string} to {string}") do |start_time, end_time|
  expect(@shift.reload.starts_at.strftime("%H:%M")).to eq(start_time)
  expect(@shift.reload.ends_at.strftime("%H:%M")).to eq(end_time)
end

When("I delete the shift") do
  visit business_schedule_week_path(
    @shift.schedule_week.business,
    @shift.schedule_week
  )

    click_button "Delete"
end

Then("the shift should no longer exist") do
  expect(Shift.exists?(@shift.id)).to be false
end

When("I try to open the edit shift form") do
  visit edit_business_schedule_week_shift_path(
    @shift.schedule_week.business,
    @shift.schedule_week,
    @shift
  )
end
