require "rails_helper"

RSpec.describe "TimeOffRequests", type: :request do
  describe "GET /time_off_requests/new" do
    it "shows the form to a signed-in employee" do
      user = User.create!(
        name: "philip",
        email: "philipsa@business.com",
        password: "password123"
      )
      business = Business.create!(name: "ShiftDesk")
      Membership.create!(user: user, business: business, role: "employee")

      post session_path, params: {
        email: user.email,
        password: "password123"
      }

      get new_time_off_request_path

      expect(response).to have_http_status(:success)
    end

    it "redirects a visitor to sign in" do
      get new_time_off_request_path

      expect(response).to redirect_to(new_session_path)
    end
  end

  describe "Manager approve and deny time off" do
    let(:manager_user) do
      User.create!(
        name: "John",
        email: "john.manager@example.com",
        password: "password123"
      )
    end

    let(:employee_user) do
      User.create!(
        name: "Jane",
        email: "jane.employee@example.com",
        password: "password123"
      )
    end

    let(:other_manager_user) do
      User.create!(
        name: "Jean-Luc",
        email: "picard.manager@example.com",
        password: "password123"
      )
    end

    let(:business) { Business.create!(name: "John's Does") }
    let(:other_business) { Business.create!(name: "Enterprise") }

    let!(:manager_membership) do
      Membership.create!(user: manager_user, business: business, role: "manager")
    end

    let!(:employee_membership) do
      Membership.create!(user: employee_user, business: business, role: "employee")
    end

    let!(:other_manager_membership) do
      Membership.create!(user: other_manager_user, business: other_business, role: "manager")
    end

    let(:schedule_week) do
      ScheduleWeek.create!(
        business: business,
        week_start: Date.new(2026, 12, 7),
        status: "draft"
      )
    end

    let!(:conflicting_shift) do
      Shift.create!(
        schedule_week: schedule_week,
        membership: employee_membership,
        starts_at: Time.zone.parse("2026-12-08 08:00:00"),
        ends_at: Time.zone.parse("2026-12-08 18:00:00")
      )
    end

    let!(:pending_request) do
      TimeOffRequest.create!(
        membership: employee_membership,
        start_date: Date.new(2026, 12, 10),
        end_date: Date.new(2026, 12, 12),
        status: "pending"
      )
    end

    def sign_in_as(user)
      post session_path, params: {
        email: user.email,
        password: "password123"
      }
    end

    describe "GET /time_off_requests" do
      it "redirects a visitor to sign in" do
        get time_off_requests_path

        expect(response).to redirect_to(new_session_path)
      end

      it "shows requests to a manager" do
        sign_in_as(manager_user)

        get time_off_requests_path

        expect(response).to have_http_status(:success)
        expect(response.body).to include("Jane")
        expect(response.body).to include("Pending")
      end

      it "lets an employee see their own request status after review" do
        pending_request.update!(
          status: "approved",
          reviewed_by: manager_membership,
          reviewed_at: Time.current
        )
        sign_in_as(employee_user)

        get time_off_requests_path

        expect(response).to have_http_status(:success)
        expect(response.body).to include("Approved")
      end

      it "shows approve and deny buttons only to managers" do
        sign_in_as(employee_user)
        get time_off_requests_path
        employee_page = Nokogiri::HTML(response.body)

        sign_in_as(manager_user)
        get time_off_requests_path
        manager_page = Nokogiri::HTML(response.body)

        expect(employee_page.css("main button").map(&:text)).not_to include("Approve", "Deny")
        expect(employee_page.at_css("main table").text).to include("Waiting for a manager")
        expect(manager_page.css("main button").map(&:text)).to include("Approve", "Deny")
      end
    end

    describe "PATCH /time_off_requests/:id/approve" do
      it "approves a request when there are no overlapping shifts" do
        sign_in_as(manager_user)

        patch approve_time_off_request_path(pending_request)

        expect(response).to redirect_to(time_off_requests_path)
        expect(pending_request.reload).to be_approved
        expect(pending_request.reviewed_by).to eq(manager_membership)
      end

      it "blocks approval and displays conflicting shift details when shifts overlap" do
        overlapping_request = TimeOffRequest.create!(
          membership: employee_membership,
          start_date: Date.new(2026, 12, 8),
          end_date: Date.new(2026, 12, 9),
          status: "pending"
        )
        sign_in_as(manager_user)

        patch approve_time_off_request_path(overlapping_request)

        expect(response).to have_http_status(:unprocessable_content)
        expect(overlapping_request.reload).to be_pending
        expect(response.body).to include("2026-12-08 08:00 - 2026-12-08 18:00")
      end

      it "blocks a manager from another business from approving" do
        sign_in_as(other_manager_user)

        patch approve_time_off_request_path(pending_request)

        expect(response).to have_http_status(:unprocessable_content)
        expect(pending_request.reload).to be_pending
      end

      it "blocks a non-manager employee from approving" do
        sign_in_as(employee_user)

        patch approve_time_off_request_path(pending_request)

        expect(response).to have_http_status(:unprocessable_content)
        expect(pending_request.reload).to be_pending
      end
    end

    describe "PATCH /time_off_requests/:id/deny" do
      it "denies a pending request" do
        sign_in_as(manager_user)

        patch deny_time_off_request_path(pending_request)

        expect(response).to redirect_to(time_off_requests_path)
        expect(pending_request.reload).to be_denied
        expect(pending_request.reviewed_by).to eq(manager_membership)
      end

      it "allows denying a request even when shifts overlap" do
        overlapping_request = TimeOffRequest.create!(
          membership: employee_membership,
          start_date: Date.new(2026, 12, 8),
          end_date: Date.new(2026, 12, 9),
          status: "pending"
        )
        sign_in_as(manager_user)

        patch deny_time_off_request_path(overlapping_request)

        expect(response).to redirect_to(time_off_requests_path)
        expect(overlapping_request.reload).to be_denied
      end

      it "blocks a non-manager employee from denying" do
        sign_in_as(employee_user)

        patch deny_time_off_request_path(pending_request)

        expect(response).to have_http_status(:unprocessable_content)
        expect(pending_request.reload).to be_pending
      end
    end
  end
end
