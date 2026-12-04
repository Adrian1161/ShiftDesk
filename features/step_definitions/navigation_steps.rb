Given("{string} is the owner of {string}") do |name, business_name|
  user = User.create!(name: name, email: "#{name.parameterize}@example.com",
                      password: "secret123", password_confirmation: "secret123")
  Membership.create!(user: user, business: Business.find_by!(name: business_name), role: "owner")
end

When("I visit the sign-in page") do
  visit new_session_path
end

When("I sign in as {string} with password {string}") do |email, password|
  fill_in "Email", with: email
  fill_in "Password", with: password
  click_button "Sign in"
end

When("I follow {string} in the navigation bar") do |link|
  within("nav[aria-label='Main']") { click_link link }
end

Then("the navigation bar should show {string}") do |labels|
  within("nav[aria-label='Main']") do
    labels.split(", ").each { |label| expect(page).to have_link(label) }
  end
end

Then("the page heading should be {string}") do |heading|
  expect(page).to have_css("main h1", text: heading)
end

Then("the navigation bar should not show {string}") do |label|
  within("nav[aria-label='Main']") { expect(page).not_to have_link(label) }
end
