require "rails_helper"

RSpec.describe "Managing employees", type: :request do
  let(:business) { Business.create!(name: "Corner Cafe") }
  let(:owner) { member("owner", "Alex Owner") }
  let(:employee) { member("employee", "Sam Employee") }

  def member(role, name)
    user = User.create!(name: name, email: "#{name.parameterize}@example.com",
                        password: "secret123", password_confirmation: "secret123")
    Membership.create!(business: business, user: user, role: role)
  end

  def sign_in(membership)
    post session_path, params: { email: membership.user.email, password: "secret123" }
  end

  it "lets the owner change an employee's role and rate" do
    sign_in(owner)

    patch business_membership_path(business, employee), params: {
      membership: { role: "manager", hourly_rate: "18.50" }
    }

    expect(response).to redirect_to(business_path(business))
    expect(employee.reload.role).to eq("manager")
    expect(employee.hourly_rate).to eq(18.50)
    follow_redirect!
    expect(response.body).to include("Employee updated.")
  end

  it "rejects a negative hourly rate" do
    sign_in(owner)

    patch business_membership_path(business, employee), params: {
      membership: { role: "manager", hourly_rate: "-1" }
    }

    expect(employee.reload.role).to eq("employee")
    expect(employee.hourly_rate).to eq(0)
    follow_redirect!
    expect(response.body).to include("Hourly rate must be greater than or equal to 0")
  end

  it "removes a former employee and leaves their shifts unassigned" do
    sign_in(owner)
    week = business.schedule_weeks.create!(week_start: Date.new(2026, 11, 2))
    shift = week.shifts.create!(membership: employee,
                                starts_at: Time.zone.local(2026, 11, 3, 9),
                                ends_at: Time.zone.local(2026, 11, 3, 17))

    delete business_membership_path(business, employee)

    expect(response).to redirect_to(business_path(business))
    expect(Membership.exists?(employee.id)).to be(false)
    expect(shift.reload.membership).to be_nil
  end

  it "does not let the owner remove or demote themself" do
    sign_in(owner)

    delete business_membership_path(business, owner)
    expect(owner.reload.role).to eq("owner")

    patch business_membership_path(business, owner), params: {
      membership: { role: "employee", hourly_rate: "12.00" }
    }
    expect(owner.reload.role).to eq("owner")
  end

  it "denies employee changes and access to another business" do
    sign_in(employee)
    patch business_membership_path(business, owner), params: {
      membership: { role: "employee", hourly_rate: "1" }
    }
    expect(response).to have_http_status(:forbidden)

    other_business = Business.create!(name: "Other Cafe")
    other_employee = Membership.create!(business: other_business, user: employee.user, role: "employee")
    patch business_membership_path(other_business, other_employee), params: {
      membership: { role: "manager", hourly_rate: "25" }
    }
    expect(response).to have_http_status(:forbidden)
  end
end
