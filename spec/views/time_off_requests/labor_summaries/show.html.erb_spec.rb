require "rails_helper"

RSpec.describe "labor_summaries/show.html.erb", type: :view do
  let(:business) { Business.create!(name: "Adam's Ambitions") }
  let(:user) do
    User.create!(
      name: "Adam Employee",
      email: "adam@example.com",
      password: "password123"
    )
  end
  let(:membership) { Membership.create!(business: business, user: user, role: "employee", hourly_rate: 20) }

  before do
    assign(:business, business)
    assign(:week_start, Date.new(2026, 11, 2))
  end

  it "renders the message and omits the table when there is no published schedule" do
    assign(:schedule_week, nil)
    assign(:rows, [])
    assign(:total_hours, 0)
    assign(:total_cost, 0)

    render

    expect(rendered).to include("No published schedule for this week.")
    expect(rendered).not_to include("<table", "0.00", "$0.00")
  end

  it "renders employee rows and totals when a published schedule is assigned" do
    schedule_week = business.schedule_weeks.create!(week_start: Date.new(2026, 11, 2), status: "published")
    assign(:schedule_week, schedule_week)
    assign(:rows, [ { membership: membership, hours: 8.0, cost: 160.0 } ])
    assign(:total_hours, 8.0)
    assign(:total_cost, 160.0)

    render

    expect(rendered).to include("Adam Employee", "8.00", "$20.00", "$160.00")
    expect(rendered).not_to include("No published schedule for this week.")
  end
end
