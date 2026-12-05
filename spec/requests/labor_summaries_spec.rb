require "rails_helper"

RSpec.describe "Weekly labor summary", type: :request do
  let(:business) { Business.create!(name: "Corner Cafe") }
  let(:owner) { member("owner", "Alex Owner") }
  let(:sam) { member("employee", "Sam Employee", rate: 20) }
  let(:pat) { member("employee", "Pat Employee", rate: 15) }
  let(:week) { business.schedule_weeks.create!(week_start: Date.new(2026, 11, 2)) }

  def member(role, name, rate: 0)
    user = User.create!(name: name, email: "#{name.parameterize}@example.com",
                        password: "secret123", password_confirmation: "secret123")
    Membership.create!(business: business, user: user, role: role, hourly_rate: rate)
  end

  def sign_in(membership)
    post session_path, params: { email: membership.user.email, password: "secret123" }
  end

  it "shows each employee's hours and cost with weekly totals" do
    sign_in(owner)
    week.shifts.create!(membership: sam,
                        starts_at: Time.zone.local(2026, 11, 3, 9),
                        ends_at: Time.zone.local(2026, 11, 3, 17))
    week.shifts.create!(membership: sam,
                        starts_at: Time.zone.local(2026, 11, 4, 9),
                        ends_at: Time.zone.local(2026, 11, 4, 13, 30))
    week.shifts.create!(membership: pat,
                        starts_at: Time.zone.local(2026, 11, 5, 10),
                        ends_at: Time.zone.local(2026, 11, 5, 16))
    week.publish

    get business_labor_summary_path(business), params: { week_start: "2026-11-04" }

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Sam Employee", "12.50", "$250.00")
    expect(response.body).to include("Pat Employee", "6.00", "$90.00")
    expect(response.body).to include("18.50", "$340.00")
  end

  it "shows a message instead of draft schedule data" do
    sign_in(owner)
    week.shifts.create!(membership: sam,
                        starts_at: Time.zone.local(2026, 11, 3, 9),
                        ends_at: Time.zone.local(2026, 11, 3, 17))

    get business_labor_summary_path(business), params: { week_start: "2026-11-02" }

    expect(response.body).to include("No published schedule for this week.")
    expect(response.body).not_to include("Sam Employee", "$160.00")
  end

  it "denies employees and members of another business" do
    week.publish
    sign_in(sam)
    get business_labor_summary_path(business), params: { week_start: "2026-11-02" }
    expect(response).to have_http_status(:forbidden)

    other_business = Business.create!(name: "Other Cafe")
    get business_labor_summary_path(other_business), params: { week_start: "2026-11-02" }
    expect(response).to have_http_status(:not_found)
  end

  it "denies managers and does not display hours or costs" do
    week.shifts.create!(membership: sam, starts_at: Time.zone.local(2026, 11, 3, 9), ends_at: Time.zone.local(2026, 11, 3, 17))
    week.publish
    manager = member("manager", "Adam Manager", rate: 25)
    sign_in(manager)

    get business_labor_summary_path(business), params: { week_start: "2026-11-02" }

    expect(response).to have_http_status(:forbidden)
    expect(response.body).not_to include("8.00", "$160.00")
  end

  it "does not display hours or costs when denying an employee" do
    week.shifts.create!(membership: sam, starts_at: Time.zone.local(2026, 11, 3, 9), ends_at: Time.zone.local(2026, 11, 3, 17))
    week.publish
    sign_in(sam)

    get business_labor_summary_path(business), params: { week_start: "2026-11-02" }

    expect(response).to have_http_status(:forbidden)
    expect(response.body).not_to include("8.00", "$160.00")
  end

  it "shows a clear message instead of zeros or blanks when no schedule exists for week" do
    sign_in(owner)
    member("employee", "Sam Employee", rate: 20)
    member("employee", "Pat Employee", rate: 15)

    get business_labor_summary_path(business), params: { week_start: "2026-11-09" }

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("No published schedule for this week")
    expect(response.body).not_to include("0.00", "$0.00")
  end

  it "redirects with an alert when week_start is invalid" do
    sign_in(owner)

    get business_labor_summary_path(business), params: { week_start: "not-a-date" }

    expect(response).to have_http_status(:redirect)
    expect(flash[:alert]).to eq("Choose a valid week.")
  end

  it "redirects unauthenticated visitors away from the labor summary page" do
    get business_labor_summary_path(business), params: { week_start: "2026-11-02" }

    expect(response).to have_http_status(:redirect)
  end

  it "does not render a labor table when no schedule is published" do
    sign_in(owner)

    get business_labor_summary_path(business), params: { week_start: "2026-11-09" }

    expect(response).to have_http_status(:ok)
    expect(response.body).not_to include("<table")
  end

  it "defaults to latest published week when week_start is omitted" do
    earlier_week = business.schedule_weeks.create!(week_start: Date.new(2026, 11, 2))
    earlier_week.shifts.create!(membership: sam, starts_at: Time.zone.local(2026, 11, 3, 9), ends_at: Time.zone.local(2026, 11, 3, 17))
    earlier_week.publish

    latest_week = business.schedule_weeks.create!(week_start: Date.new(2026, 11, 16))
    latest_week.shifts.create!(membership: pat, starts_at: Time.zone.local(2026, 11, 17, 10), ends_at: Time.zone.local(2026, 11, 17, 15))
    latest_week.publish

    sign_in(owner)
    get business_labor_summary_path(business)

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Pat Employee", "5.00", "$75.00")
    expect(response.body).not_to include("8.00", "$160.00")
  end

  it "falls back to current week when week_start is omitted and no published week exists" do
    business.schedule_weeks.create!(week_start: Date.new(2026, 11, 2))
    sign_in(owner)

    get business_labor_summary_path(business)

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("No published schedule for this week.")
  end
end
