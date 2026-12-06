Given("{string} has an owner {string} and an employee {string}") do |business_name, owner_name, employee_name|
  business = Business.create!(name: business_name)
  { owner_name => "owner", employee_name => "employee" }.each do |name, role|
    user = User.create!(name: name, email: "#{name.parameterize}@example.com",
                        password: "secret123", password_confirmation: "secret123")
    Membership.create!(user: user, business: business, role: role)
  end
end

When("I set {string} to manager at {int} dollars per hour") do |name, rate|
  select "Manager", from: "Role for #{name}"
  fill_in "Hourly rate for #{name}", with: rate
  click_button "Save changes"
end

When("I set {string} to employee at {int} dollars per hour") do |name, rate|
  select "Employee", from: "Role for #{name}"
  fill_in "Hourly rate for #{name}", with: rate
  click_button "Save changes"
end

When("I remove {string} from the team") do |name|
  click_button "Remove #{name}"
end

When("I select the week of {string}") do |date|
  fill_in "Week containing", with: date
  click_button "Show week"
end

When("I visit the weekly labor summary for {string}") do |business_name|
  business = Business.find_by!(name: business_name)
  visit business_labor_summary_path(business)
end
