require "rails_helper"

RSpec.describe "Employee time-off requests", type: :request do
  let(:business) { Business.create!(name: "Corner Cafe") }
  let(:employee) { User.create!(name: "Sam Employee", email: "sam@example.com", password: "password123") }
  let(:manager) { User.create!(name: "Morgan Manager", email: "morgan@example.com", password: "password123") }
  let(:other_employee) { User.create!(name: "Taylor Employee", email: "taylor@example.com", password: "password123") }

  let!(:membership) { Membership.create!(user: employee, business: business, role: "employee") }
  let!(:manager_membership) { Membership.create!(user: manager, business: business, role: "manager") }
  let!(:other_membership) { Membership.create!(user: other_employee, business: business, role: "employee") }

  let(:start_date) { Date.current + 15 }
  let(:end_date) { Date.current + 17 }

  let!(:time_off) do
    TimeOffRequest.create!(membership: membership, start_date: start_date, end_date: end_date)
  end

  def sign_in(user)
    post session_path, params: { email: user.email, password: "password123" }
  end

  def row_for(name)
    Nokogiri::HTML(response.body).css("tbody tr").find { |row| row.text.include?(name) }
  end

  it "requires a login to edit, update, or cancel" do
    get edit_time_off_request_path(time_off)
    expect(response).to redirect_to(new_session_path)
    patch time_off_request_path(time_off), params: {
      time_off_request: { start_date: start_date + 1 }
    }
    expect(response).to redirect_to(new_session_path)
    patch cancel_time_off_request_path(time_off)
    expect(response).to redirect_to(new_session_path)
    expect(time_off.reload).to be_pending
  end

  it "creates a pending request and shows it to the manager" do
    sign_in(employee)
    expect {
      post time_off_requests_path, params: {
        time_off_request: {
          membership_id: membership.id,
          start_date: start_date + 5,
          end_date: end_date + 5,
          status: "approved"
        }
      }
    }.to change(TimeOffRequest, :count).by(1)
    created = TimeOffRequest.order(:id).last
    expect(created.status).to eq("pending")
    expect(created.membership).to eq(membership)
    sign_in(manager)
    get time_off_requests_path
    row = row_for("Sam Employee")
    expect(row.text).to include((start_date + 5).strftime("%b %-d, %Y"), "Pending")
  end

  it "does not let an employee submit a request for another employee" do
    sign_in(employee)
    expect {
      post time_off_requests_path, params: {
        time_off_request: {
          membership_id: other_membership.id,
          start_date: start_date,
          end_date: end_date
        }
      }
    }.not_to change(TimeOffRequest, :count)
    expect(response).to have_http_status(:unprocessable_content)
  end

  it "updates pending dates, ignores ownership and status changes, and shows the update to the manager" do
    sign_in(employee)
    patch time_off_request_path(time_off), params: {
      time_off_request: {
        start_date: start_date + 2,
        end_date: end_date + 2,
        membership_id: other_membership.id,
        status: "approved",
        lock_version: time_off.lock_version
      }
    }
    expect(response).to redirect_to(time_off_requests_path)
    expect(time_off.reload).to have_attributes(
                                 start_date: start_date + 2,
                                 end_date: end_date + 2,
                                 status: "pending",
                                 membership_id: membership.id
                               )

    sign_in(manager)
    get time_off_requests_path
    row = row_for("Sam Employee")
    expect(row.text).to include((start_date + 2).strftime("%b %-d, %Y"), "Pending")
  end

  it "shows validation errors without saving invalid dates" do
    sign_in(employee)
    patch time_off_request_path(time_off), params: {
      time_off_request: { start_date: end_date + 1, end_date: end_date }
    }
    expect(response).to have_http_status(:unprocessable_content)
    expect(response.body).to include("End date cannot be before the start date")
    expect(time_off.reload.start_date).to eq(start_date)
  end

  it "does not allow edited dates in the past" do
    sign_in(employee)
    patch time_off_request_path(time_off), params: {
      time_off_request: { start_date: Date.current - 2, end_date: Date.current - 1 }
    }
    expect(response).to have_http_status(:unprocessable_content)
    expect(response.body).to include("Start date cannot be in the past")
    expect(time_off.reload.start_date).to eq(start_date)
  end

  it "keeps a cancelled request visible to the manager and prevents review" do
    sign_in(employee)
    patch cancel_time_off_request_path(time_off)
    expect(response).to redirect_to(time_off_requests_path)
    expect(time_off.reload.status).to eq("cancelled")
    sign_in(manager)
    get time_off_requests_path
    expect(row_for("Sam Employee").text).to include("Cancelled")
    patch approve_time_off_request_path(time_off)
    expect(response).to have_http_status(:unprocessable_content)
    patch deny_time_off_request_path(time_off)
    expect(response).to have_http_status(:unprocessable_content)
    expect(time_off.reload.status).to eq("cancelled")
  end

  %w[approved denied cancelled].each do |status|
    it "does not allow an employee to edit or cancel a #{status} request" do
      time_off.update!(status: status)
      sign_in(employee)
      get edit_time_off_request_path(time_off)
      expect(response).to redirect_to(time_off_requests_path)
      patch time_off_request_path(time_off), params: {
        time_off_request: { start_date: start_date + 1, end_date: end_date + 1 }
      }
      expect(response).to redirect_to(time_off_requests_path)
      patch cancel_time_off_request_path(time_off)
      expect(response).to redirect_to(time_off_requests_path)
      expect(time_off.reload).to have_attributes(
                                   status: status,
                                   start_date: start_date,
                                   end_date: end_date
                                 )
    end
  end

  it "does not let another employee or a manager edit or cancel someone else's request" do
    [ other_employee, manager ].each do |user|
      sign_in(user)
      get edit_time_off_request_path(time_off)
      expect(response).to have_http_status(:not_found)
      patch time_off_request_path(time_off), params: {
        time_off_request: { start_date: start_date + 1, end_date: end_date + 1 }
      }
      expect(response).to have_http_status(:not_found)
      patch cancel_time_off_request_path(time_off)
      expect(response).to have_http_status(:not_found)
    end
    expect(time_off.reload).to have_attributes(status: "pending", start_date: start_date)
  end

  it "does not show another business's requests to the manager" do
    other_business = Business.create!(name: "Other Cafe")
    outsider = User.create!(
      name: "Outside Employee",
      email: "outside@example.com",
      password: "password123"
    )
    outsider_membership = Membership.create!(
      user: outsider,
      business: other_business,
      role: "employee"
    )
    TimeOffRequest.create!(
      membership: outsider_membership,
      start_date: start_date,
      end_date: end_date
    )
    sign_in(manager)
    get time_off_requests_path
    expect(row_for("Sam Employee")).to be_present
    expect(row_for("Outside Employee")).to be_nil
  end

  it "does not save an edit from a form opened before the manager approved the request" do
    old_version = time_off.lock_version
    time_off.approve!(manager_membership)
    sign_in(employee)
    patch time_off_request_path(time_off), params: {
      time_off_request: {
        start_date: start_date + 1,
        end_date: end_date + 1,
        lock_version: old_version
      }
    }
    expect(response).to redirect_to(time_off_requests_path)
    expect(time_off.reload).to have_attributes(status: "approved", start_date: start_date)
  end

  it "rejects a stale edit form if another update has already been saved" do
    old_version = time_off.lock_version
    time_off.update!(start_date: start_date + 1)
    sign_in(employee)
    patch time_off_request_path(time_off), params: {
      time_off_request: {
        start_date: start_date + 2,
        end_date: end_date + 2,
        lock_version: old_version
      }
    }
    expect(response).to redirect_to(time_off_requests_path)
    expect(flash[:alert]).to include("This request has changed")
    expect(time_off.reload.start_date).to eq(start_date + 1)
  end

  it "does not let a stale manager review overwrite a cancellation" do
    stale_request = TimeOffRequest.find(time_off.id)
    time_off.update!(status: "cancelled")
    expect {
      stale_request.approve!(manager_membership)
    }.to raise_error(ActiveRecord::StaleObjectError)
    expect(time_off.reload.status).to eq("cancelled")
  end
end
