require "rails_helper"

RSpec.describe "Matching shift offers", type: :request do
  let(:business) { Business.create!(name: "Corner Cafe") }
  let(:week) do
    business.schedule_weeks.create!(
      week_start: Date.new(2026, 11, 2),
      status: :published
    )
  end

  def member(name)
    user = User.create!(
      name: name,
      email: "#{name.parameterize}@example.com",
      password: "secret123"
    )
    business.memberships.create!(user: user, role: "employee")
  end

  let(:sam) { member("Sam Employee") }
  let(:casey) { member("Casey Coworker") }
  let(:shift) do
    week.shifts.create!(
      membership: sam,
      starts_at: Time.zone.parse("2026-11-05 09:00"),
      ends_at: Time.zone.parse("2026-11-05 17:00")
    )
  end
  let(:offer) { SwapRequest.create!(shift: shift, requester: sam) }

  around do |example|
    travel_to(Time.zone.local(2026, 11, 4, 12)) { example.run }
  end

  before do
    offer

    casey.availabilities.create!(
      day_of_week: 4,
      start_time: "09:00",
      end_time: "17:00"
    )

    post session_path, params: {
      email: casey.user.email,
      password: "secret123"
    }
  end

  def open_offers
    get business_swap_requests_path(business)
  end

  it "shows an offer that fits the employee's availability" do
    open_offers
    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Sam Employee", "Thursday, Nov 5, 2026", "Accept")
  end

  it "shows only offers that fit" do
    jamie = member("Jamie Coworker")
    friday_shift = week.shifts.create!(
      membership: jamie,
      starts_at: Time.zone.parse("2026-11-06 09:00"),
      ends_at: Time.zone.parse("2026-11-06 17:00")
    )
    SwapRequest.create!(shift: friday_shift, requester: jamie)
    open_offers
    expect(response.body).to include("Sam Employee")
    expect(response.body).not_to include("Jamie Coworker")
  end

  it "shows the empty message when the employee has no availability" do
    casey.availabilities.destroy_all
    open_offers
    expect(response.body).not_to include("Sam Employee")
    expect(response.body).to include("No shift offers fit your availability, time off, and schedule.")
  end

  it "hides an offer that starts before the availability window" do
    casey.availabilities.first.update!(start_time: "10:00")
    open_offers
    expect(response.body).not_to include("Sam Employee")
  end

  it "hides an offer that ends after the availability window" do
    casey.availabilities.first.update!(end_time: "16:00")
    open_offers
    expect(response.body).not_to include("Sam Employee")
  end

  it "allows adjacent availability windows that cover the whole shift" do
    casey.availabilities.first.update!(end_time: "13:00")
    casey.availabilities.create!(
      day_of_week: 4,
      start_time: "13:00",
      end_time: "17:00"
    )
    open_offers
    expect(response.body).to include("Sam Employee")
  end

  it "hides an offer when there is a gap between availability windows" do
    casey.availabilities.first.update!(end_time: "13:00")
    casey.availabilities.create!(
      day_of_week: 4,
      start_time: "13:01",
      end_time: "17:00"
    )
    open_offers
    expect(response.body).not_to include("Sam Employee")
  end

  %w[pending approved].each do |status|
    it "hides an offer on a #{status} time-off date" do
      casey.time_off_requests.create!(
        start_date: Date.new(2026, 11, 5),
        end_date: Date.new(2026, 11, 5),
        status: status
      )
      open_offers
      expect(response.body).not_to include("Sam Employee")
    end
  end

  it "does not block an offer for denied time off" do
    casey.time_off_requests.create!(
      start_date: Date.new(2026, 11, 5),
      end_date: Date.new(2026, 11, 5),
      status: "denied"
    )
    open_offers
    expect(response.body).to include("Sam Employee")
  end

  it "hides an offer that overlaps an existing shift" do
    week.shifts.create!(
      membership: casey,
      starts_at: Time.zone.parse("2026-11-05 12:00"),
      ends_at: Time.zone.parse("2026-11-05 18:00")
    )
    open_offers
    expect(response.body).not_to include("Sam Employee")
  end

  it "allows a shift that ends exactly when the offer starts" do
    week.shifts.create!(
      membership: casey,
      starts_at: Time.zone.parse("2026-11-05 08:00"),
      ends_at: Time.zone.parse("2026-11-05 09:00")
    )
    open_offers
    expect(response.body).to include("Sam Employee")
  end

  it "checks for overlapping shifts at another business" do
    other_business = Business.create!(name: "Other Cafe")
    other_membership = other_business.memberships.create!(
      user: casey.user,
      role: "employee"
    )
    other_week = other_business.schedule_weeks.create!(
      week_start: Date.new(2026, 11, 2),
      status: :published
    )
    other_week.shifts.create!(
      membership: other_membership,
      starts_at: Time.zone.parse("2026-11-05 12:00"),
      ends_at: Time.zone.parse("2026-11-05 18:00")
    )
    open_offers
    expect(response.body).not_to include("Sam Employee")
  end

  it "does not accept an offer if availability changed after the page was opened" do
    open_offers
    expect(response.body).to include("Sam Employee")
    casey.availabilities.destroy_all
    patch accept_business_swap_request_path(business, offer)
    expect(offer.reload).to be_offered
    follow_redirect!
    expect(response.body).to include("This shift no longer fits your availability, time off, or existing shifts.")
  end
end
