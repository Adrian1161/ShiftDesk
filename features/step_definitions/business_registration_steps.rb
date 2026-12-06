Given("I am on the business registration page") do
  visit root_path
end

When("I register {string} as {string} with email {string} and password {string}") do |business, owner, email, password|
  fill_in "Business name", with: business
  fill_in "Your name", with: owner
  fill_in "Email", with: email
  fill_in "Password", with: password
  fill_in "Password confirmation", with: password
  click_button "Create business"
end

Then("I should see {string}") do |text|
  expect(page).to have_content(text)
end

When("I invite {string} to the business") do |email|
  click_link "Invite an employee"
  fill_in "Employee email", with: email
  click_button "Send invitation"
end

Then("an invitation email should be sent to {string}") do |email|
  expect(ActionMailer::Base.deliveries.last.to).to eq([ email ])
end

When("the employee accepts the invitation as {string} with password {string}") do |name, password|
  step %(the invitee joins as "#{name}" with password "#{password}" and confirmation "#{password}")
end

# The owner's invitation, created directly so the scenario can start at the invitee's link.
Given("{string} has invited {string} to join") do |owner_name, email|
  owner = Membership.joins(:user).find_by!(users: { name: owner_name }, role: "owner")
  owner.business.invitations.create!(email: email, invited_by: owner.user)
end

When("the invitee joins as {string} with password {string} and confirmation {string}") do |name, password, confirmation|
  visit invitation_link
  fill_in "Your name", with: name
  fill_in "Choose a password", with: password
  fill_in "Password confirmation", with: confirmation
  click_button "Join business"
end

When("the invitee joins with their existing password {string}") do |password|
  visit invitation_link
  fill_in "Your password", with: password
  click_button "Join business"
end

When("someone opens the same invitation link again") do
  visit invitation_link
end

# The link from the most recent invitation email.
def invitation_link
  accept_invitation_path(token: Invitation.last.signed_id(purpose: :join, expires_in: 7.days))
end
