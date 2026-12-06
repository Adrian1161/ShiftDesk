require "rails_helper"

RSpec.describe "ApplicationController authorization", type: :request do
    let(:password) { "Password123!" }
    let(:business_a) { Business.create!(name: "Corner Cafe") }
    let(:business_b) { Business.create!(name: "Other Bistro") }

    let(:schedule_week) do
        ScheduleWeek.create!(
            business: business_a,
            week_start: Date.current.beginning_of_week
        )
    end

    let(:user_a) do
        User.create!(
            name: "Alex User",
            email: "alex@example.com",
            password: password,
            password_confirmation: password
        )
    end

    let(:outsider) do
        User.create!(
            name: "Outsider User",
            email: "outsider@example.com",
            password: password,
            password_confirmation: password
        )
    end

    let(:manager_user) do
        user = User.create!(
            name: "Morgan Manager",
            email: "morgan@example.com",
            password: password,
            password_confirmation: password
        )
        Membership.create!(user: user, business: business_a, role: "manager", hourly_rate: 20.0)
        user
    end

    before do
        Membership.create!(user: user_a, business: business_a, role: "employee", hourly_rate: 15.0)
    end

    def sign_in(user)
        post session_path, params: { email: user.email, password: password }
        raise "Sign-in failed for #{user.email} (status #{response.status})" unless session[:user_id] == user.id
    end

    it "redirects unauthenticated users to sign in when login is required" do
        get business_path(business_a)
        expect(response).to redirect_to(new_session_path)
        expect(flash[:alert]).to eq("Please sign in first.")
    end

    it "allows an authenticated member to access their own business" do
        sign_in(user_a)
        get business_path(business_a)
        expect(response).to have_http_status(:ok)
    end

    it "returns not found when a non-member requests a business via BusinessesController#show" do
        sign_in(outsider)
        get business_path(business_a)
        expect(response).to have_http_status(:not_found)
    end

    it "blocks non-managers from accessing new shift form" do
        sign_in(user_a)
        get new_business_schedule_week_shift_path(business_a, schedule_week)
        expect(response).to have_http_status(:forbidden)
    end

    it "allows managers to access new shift form" do
        sign_in(manager_user)
        get new_business_schedule_week_shift_path(business_a, schedule_week)
        expect(response).to have_http_status(:ok)
    end
end