# frozen_string_literal: true

Given("a business exists") do
  @business = Business.create!(
    name: "Walmart"
  )
end

Given("a manager exists for the business") do
  user = User.create!(
    name: "Morgan Manager",
    email: "manager@example.com",
    password: "secret123",
    password_confirmation: "secret123"
  )

  @manager = Membership.create!(
    user: user,
    business: @business,
    role: "manager"
  )
end

Given("two employees belong to the business") do
  tom = User.create!(
    name: "Tom Employee",
    email: "tom@example.com",
    password: "secret123",
    password_confirmation: "secret123"
  )

  jeff = User.create!(
    name: "Jeff Employee",
    email: "jeff@gmail.com",
    password: "secret123",
    password_confirmation: "secret123"
  )

  @employee = Membership.create!(
    user: tom,
    business: @business,
    role: "employee"
  )

  @coworker = Membership.create!(
    user: jeff,
    business: @business,
    role: "employee"
  )
end

Given("a published schedule exists for the business") do
  @week = @business.schedule_weeks.create!(
    week_start: Date.new(2030, 12, 2),
    status: :published
  )
end

Given("a shift swap has been accepted by another employee") do
  @shift = @week.shifts.create!(
    membership: @employee,
    starts_at: Time.zone.parse("2030-12-03 09:00"),
    ends_at: Time.zone.parse("2030-12-03 17:00")
  )

  @swap_request = SwapRequest.create!(
    shift: @shift,
    requester: @employee
  )

  @swap_request.accept_by(@coworker)
end

When("the manager visits the pending swap approvals page") do
  post session_path,
       {
         email: @manager.user.email,
         password: "secret123"
       }

  get business_swap_approvals_path(@business)
end

Then("the manager should see the pending swap request") do
  expect(last_response.status).to eq(200)
end

Then("the manager should see both employees involved in the swap") do
  expect(last_response.body).to include("Tom Employee", "Jeff Employee")
end

When("the manager approves the swap request") do
  post session_path,
       {
         email: @manager.user.email,
         password: "secret123"
       }

    patch approve_business_swap_approval_path(@business, @swap_request)
end

When("the business owner approves the swap request") do
  owner = User.create!(name: "Olivia Owner", email: "owner@example.com",
                       password: "secret123", password_confirmation: "secret123")
  Membership.create!(user: owner, business: @business, role: "owner")
  post session_path, { email: owner.email, password: "secret123" }

  patch approve_business_swap_approval_path(@business, @swap_request)
end

Then("the swap request should be approved") do
  expect(@swap_request.reload.status).to eq("approved")
end

Then("the shift should belong to the employee who accepted it") do
  expect(@shift.reload.membership).to eq(@coworker)
end

When("the manager rejects the swap request") do
  post session_path,
       {
         email: @manager.user.email,
         password: "secret123"
       }

  patch reject_business_swap_approval_path(@business, @swap_request)
end

Then("the swap request should be rejected") do
  expect(@swap_request.reload.status).to eq("rejected")
end

Then("the shift should remain assigned to the original employee") do
  expect(@shift.reload.membership).to eq(@employee)
end

Given("an employee is signed in") do
  post session_path,
       {
         email: @employee.user.email,
         password: "secret123"
       }
end

When("the employee visits the pending swap approvals page") do
  get business_swap_approvals_path(@business)
end

Then("the employee should be redirected to the home page") do
  expect(last_response.status).to eq(302)
  expect(last_response.headers["Location"]).to include(root_path)
end

When("an unauthenticated user visits the pending swap approvals page") do
  get business_swap_approvals_path(@business)
end

Then("the user should be redirected to the sign in page") do
  expect(last_response.status).to eq(302)
  expect(last_response.headers["Location"]).to include(new_session_path)
end

Given("a swap request has already been rejected") do
  step "a shift swap has been accepted by another employee"
  @swap_request.update!(status: :rejected)
end

Given("a swap request has already been approved") do
  step "a shift swap has been accepted by another employee"
  @swap_request.update!(status: :approved)
end

Then("the swap request should remain rejected") do
  expect(@swap_request.reload.status).to eq("rejected")
end

Then("the swap request should remain approved") do
  expect(@swap_request.reload.status).to eq("approved")
end

Then("the manager should see an alert that the swap is no longer awaiting approval") do
    follow_redirect!
    expect(last_response.body).to include("This swap request is no longer awaiting approval.")
end

# Jeff (the coworker) already works midday on the day of Tom's shift (2030-12-03, 09:00-17:00).
Given("an accepted shift swap would give the coworker overlapping shifts") do
  step "a shift swap has been accepted by another employee"
  @week.shifts.create!(
    membership: @coworker,
    starts_at: Time.zone.parse("2030-12-03 12:00"),
    ends_at: Time.zone.parse("2030-12-03 20:00")
  )
end

Then("the manager should see the overlapping shift listed as a warning") do
  expect(last_response.body).to include("Jeff Employee already works overlapping shifts:", "2030-12-03 12:00 - 2030-12-03 20:00")
end

Then("the manager should see an error listing the overlapping shift") do
  expect(@swap_request.reload.status).to eq("accepted")
  follow_redirect!
  expect(last_response.body).to include("Cannot approve swap request due to overlapping assigned shifts: " \
                                        "2030-12-03 12:00 - 2030-12-03 20:00")
end

When("the manager tries to approve the swap request") do
  step "the manager approves the swap request"
end

When("the manager tries to reject the swap request") do
  step "the manager rejects the swap request"
end
