require "rails_helper"
RSpec.describe "Swap approvals", type: :request do
    let(:business) { Business.create!(name: "Corner Cafe") }

    let(:week) do
  business.schedule_weeks.create!(
    week_start: Date.new(2026, 11, 2),
    status: :published
  )
    end

    def member(name, role: "employee")
        user = User.create!(
            name: name,
            email: "#{name.parameterize}@example.com",
            password: "secret123",
            password_confirmation: "secret123"
        )

        Membership.create!(user: user, business: business, role: role)
    end

    def sign_in(membership)
        post session_path,
            params: { email: membership.user.email, password: "secret123" }
    end

    let(:manager) { member("Morgan Manager", role: "manager") }
    let(:tom) { member("Tom Employee") }
    let(:jeff) { member("Jeff Coworker") }

    let(:shift) do
        week.shifts.create!(
            membership: tom,
            starts_at: Time.zone.parse("2030-11-09 09:00"),
            ends_at: Time.zone.parse("2030-11-09 17:00")
        )
    end

    let(:swap_request) do
        request = SwapRequest.create!(shift: shift, requester: tom)
        request.accept_by(jeff)
        request
    end


    it "requires signing in" do
        get business_swap_approvals_path(business)

        expect(response).to redirect_to(new_session_path)
    end

    it "allows a manager to view pending approvals" do
        swap_request
        sign_in(manager)
        get business_swap_approvals_path(business)
        expect(response).to have_http_status(:ok)
        expect(response.body).to include("Tom Employee", "Jeff Coworker")
    end

    it "does not allow an employee to view pending approvals" do
        sign_in(tom)
        get business_swap_approvals_path(business)
        expect(response).to redirect_to(root_path)
    end

    it "allows a manager to approve a swap request" do
        swap_request
        sign_in(manager)
        patch approve_business_swap_approval_path(business, swap_request)
        expect(swap_request.reload.status).to eq("approved")
        expect(shift.reload.membership).to eq(jeff)
    end

    it "allows the owner to approve a swap request" do
        swap_request
        sign_in(member("Alex Owner", role: "owner"))
        patch approve_business_swap_approval_path(business, swap_request)
        expect(swap_request.reload.status).to eq("approved")
        expect(shift.reload.membership).to eq(jeff)
        expect(flash[:notice]).to eq("Swap request approved successfully.")
    end

    it "allows a manager to deny a swap request" do
        swap_request
        sign_in(manager)
        patch reject_business_swap_approval_path(business, swap_request)
        expect(swap_request.reload.status).to eq("rejected")
        expect(shift.reload.membership).to eq(tom)
    end

    it "does not allow a manager to to reject an approved swap" do
        swap_request.update!(status: :rejected)
        sign_in(manager)
        patch approve_business_swap_approval_path(business, swap_request)
        expect(swap_request.reload.status).to eq("rejected")
        expect(response).to redirect_to(business_swap_approvals_path(business))
        expect(flash[:alert]).to eq("This swap request is no longer awaiting approval.")
    end

    it "does not reject a swap request that is no longer pending" do
        swap_request.update!(status: :approved)
        sign_in(manager)
        patch reject_business_swap_approval_path(business, swap_request)
        expect(swap_request.reload.status).to eq("approved")
        expect(response).to redirect_to(business_swap_approvals_path(business))
        expect(flash[:alert]).to eq("This swap request is no longer awaiting approval.")
    end

    it "shows overlapping shift details on pending approvals page when coworker has a conflict" do
        week.shifts.create!(
            membership: jeff,
            starts_at: Time.zone.parse("2030-11-09 13:00"),
            ends_at: Time.zone.parse("2030-11-09 19:00")
        )
        swap_request
        sign_in(manager)

        get business_swap_approvals_path(business)

        expect(response).to have_http_status(:ok)
        expect(response.body).to include("2030-11-09 13:00 - 2030-11-09 19:00")
    end

    it "blocks approval with a clear error and leaves the swap unchanged when approving gives the coworker overlapping shifts" do
        week.shifts.create!(
            membership: jeff,
            starts_at: Time.zone.parse("2030-11-09 13:00"),
            ends_at: Time.zone.parse("2030-11-09 19:00")
        )
        swap_request
        sign_in(manager)

        patch approve_business_swap_approval_path(business, swap_request)

        expect(response).to redirect_to(business_swap_approvals_path(business))
        expect(swap_request.reload).to be_accepted
        expect(swap_request.taker).to eq(jeff)
        expect(shift.reload.membership).to eq(tom)
        expect(flash[:alert]).to include("2030-11-09 13:00 - 2030-11-09 19:00")
    end

    it "blocks approval and leaves the swap unchanged when someone without manager rights tries to approve" do
        swap_request
        sign_in(jeff)

        patch approve_business_swap_approval_path(business, swap_request)

        expect(response).to redirect_to(root_path)
        expect(swap_request.reload).to be_accepted
        expect(swap_request.taker).to eq(jeff)
        expect(shift.reload.membership).to eq(tom)
        expect(flash[:alert]).to eq("You are not authorized to access this page")
    end
end
