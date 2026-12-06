require "rails_helper"

RSpec.describe "Offering and accepting shift swaps", type: :request do
  let(:business) { Business.create!(name: "Corner Cafe") }
  let(:week) { business.schedule_weeks.create!(week_start: Date.new(2026, 11, 2), status: :published) }

  def member(name, business: self.business)
    user = User.create!(name: name, email: "#{name.parameterize}@example.com",
                        password: "secret123", password_confirmation: "secret123")
    Membership.create!(user: user, business: business, role: "employee")
  end

  def sign_in(membership)
    post session_path, params: { email: membership.user.email, password: "secret123" }
  end

  let(:sam) { member("Sam Employee") }
  let(:casey) { member("Casey Coworker") }
  let(:shift) do
    week.shifts.create!(membership: sam, starts_at: Time.zone.parse("2026-11-05 09:00"),
                        ends_at: Time.zone.parse("2026-11-05 17:00"))
  end

  # "Now" is Wednesday, Nov 4, 2026 at noon.
  around { |example| travel_to(Time.zone.local(2026, 11, 4, 12)) { example.run } }

  before do
    casey.availabilities.create!(
      day_of_week: 4,
      start_time: "09:00",
      end_time: "17:00"
    )
  end

  it "requires signing in" do
    get business_swap_requests_path(business)

    expect(response).to redirect_to(new_session_path)
  end

  describe "offering a shift" do
    it "offers my upcoming shift and shows it as offered" do
      sign_in(sam)

      expect {
        post business_swap_requests_path(business, shift_id: shift.id)
      }.to change(SwapRequest, :count).by(1)

      expect(response).to redirect_to(business_upcoming_shifts_path(business))
      follow_redirect!
      expect(response.body).to include("Your shift on Thursday, Nov 5 at 9:00 AM is offered to your coworkers.")
      expect(response.body).to include("Offered, waiting for a coworker to accept")
    end

    it "shows an offer button only for shifts that are not already offered" do
      sign_in(sam)
      shift

      get business_upcoming_shifts_path(business)
      expect(response.body).to include("Offer to a coworker")

      SwapRequest.create!(shift: shift, requester: sam)
      get business_upcoming_shifts_path(business)
      expect(response.body).not_to include("Offer to a coworker")
    end

    it "explains why when the shift is already offered" do
      SwapRequest.create!(shift: shift, requester: sam)
      sign_in(sam)

      expect {
        post business_swap_requests_path(business, shift_id: shift.id)
      }.not_to change(SwapRequest, :count)

      follow_redirect!
      expect(response.body).to include("Shift is already offered to your coworkers")
    end

    it "does not let me offer a coworker's shift" do
      sign_in(casey)

      post business_swap_requests_path(business, shift_id: shift.id)

      expect(response).to have_http_status(:not_found)
      expect(SwapRequest.count).to eq(0)
    end
  end

  describe "the shift offers page" do
    it "lists coworkers' offers but not my own" do
      SwapRequest.create!(shift: shift, requester: sam)

      sign_in(casey)
      get business_swap_requests_path(business)
      expect(response.body).to include("Sam Employee", "Thursday, Nov 5, 2026", "9:00 AM – 5:00 PM", "Accept")

      sign_in(sam)
      get business_swap_requests_path(business)
      expect(response.body).to include("No shift offers fit your availability, time off, and schedule.")
    end

    it "does not list offers from another business" do
      other_business = Business.create!(name: "Other Cafe")
      other_week = other_business.schedule_weeks.create!(week_start: Date.new(2026, 11, 2), status: :published)
      outsider = member("Olly Outsider", business: other_business)
      other_shift = other_week.shifts.create!(membership: outsider, starts_at: Time.zone.parse("2026-11-06 09:00"),
                                              ends_at: Time.zone.parse("2026-11-06 17:00"))
      SwapRequest.create!(shift: other_shift, requester: outsider)
      sign_in(casey)

      get business_swap_requests_path(business)

      expect(response.body).not_to include("Olly Outsider")
    end

    it "does not show anything to someone outside the business" do
      outsider = member("Olly Outsider", business: Business.create!(name: "Other Cafe"))
      sign_in(outsider)

      get business_swap_requests_path(business)

      expect(response).to have_http_status(:not_found)
    end
  end

  describe "accepting an offer" do
    let!(:swap_request) { SwapRequest.create!(shift: shift, requester: sam) }

    it "accepts the offer pending manager approval and keeps the shift with the original employee" do
      sign_in(casey)

      patch accept_business_swap_request_path(business, swap_request)

      expect(swap_request.reload).to be_accepted
      expect(swap_request.taker).to eq(casey)
      expect(shift.reload.membership).to eq(sam)
      follow_redirect!
      expect(response.body).to include("It becomes yours once a manager approves it.")
      expect(response.body).to include("from Sam Employee: waiting for manager approval")
    end

    it "shows the original employee who accepted their shift" do
      swap_request.accept_by(casey)
      sign_in(sam)

      get business_upcoming_shifts_path(business)

      expect(response.body).to include("Accepted by Casey Coworker, waiting for manager approval")
    end

    it "explains why when the offer was already taken" do
      swap_request.accept_by(casey)
      sign_in(member("Riley Coworker"))

      patch accept_business_swap_request_path(business, swap_request)

      follow_redirect!
      expect(response.body).to include("This shift is no longer up for grabs.")
      expect(swap_request.reload.taker).to eq(casey)
    end

    it "does not let someone from another business accept" do
      outsider = member("Olly Outsider", business: Business.create!(name: "Other Cafe"))
      sign_in(outsider)

      patch accept_business_swap_request_path(business, swap_request)

      expect(response).to have_http_status(:not_found)
      expect(swap_request.reload).to be_offered
    end
  end
end
