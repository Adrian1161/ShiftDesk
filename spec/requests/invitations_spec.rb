require "rails_helper"

RSpec.describe "Invitations", type: :request do
    let(:password) { "Password123!" }
    let(:business) { Business.create!(name: "Corner Cafe") }

    let(:owner) do
        user = User.create!(
        name: "Sam Owner",
        email: "owner@example.com",
        password: password,
        password_confirmation: password
        )
        Membership.create!(user: user, business: business, role: "owner", hourly_rate: 25.0)
        user
    end

    let(:employee) do
        user = User.create!(
        name: "Taylor Employee",
        email: "employee@example.com",
        password: password,
        password_confirmation: password
        )
        Membership.create!(user: user, business: business, role: "employee", hourly_rate: 15.0)
        user
    end

    let(:invitation) do
        Invitation.create!(
        business: business,
        email: "invitee@example.com",
        invited_by: owner
        )
    end

    def sign_in(user)
        post session_path, params: { email: user.email, password: password }
    end

    def join_token_for(inv)
        inv.signed_id(purpose: :join)
    end

    describe "GET /businesses/:business_id/invitations/new" do
        it "redirects unauthenticated users to the sign-in page" do
        get new_business_invitation_path(business)
        expect(response).to redirect_to(new_session_path)
        end

        it "returns forbidden for non-owners" do
        sign_in(employee)
        get new_business_invitation_path(business)
        expect(response).to have_http_status(:forbidden)
        end

        it "renders the new invitation form for owners" do
        sign_in(owner)
        get new_business_invitation_path(business)
        expect(response).to have_http_status(:ok)
        end
    end

    describe "POST /businesses/:business_id/invitations" do
        it "creates an invitation and redirects to the business" do
        sign_in(owner)
        post business_invitations_path(business), params: { invitation: { email: "newuser@example.com" } }
        expect(response).to redirect_to(business_path(business))
        end

        it "renders unprocessable_content when invitation attributes are invalid" do
        sign_in(owner)
        post business_invitations_path(business), params: { invitation: { email: "" } }
        expect(response).to have_http_status(:unprocessable_content)
        end
    end

    describe "GET /invitations/accept/:token" do
        it "returns gone for an invalid token" do
        get accept_invitation_path(token: "invalid-token")
        expect(response).to have_http_status(:gone)
        end

        it "returns gone for an already accepted invitation" do
        invitation.update!(accepted_at: Time.current)
        get accept_invitation_path(token: join_token_for(invitation))
        expect(response).to have_http_status(:gone)
        end

        it "renders the accept page for a valid invitation" do
        get accept_invitation_path(token: join_token_for(invitation))
        expect(response).to have_http_status(:ok)
        end
    end

    describe "POST /invitations/accept/:token" do
        it "creates a new user, assigns an employee membership, and signs them in" do
        post accept_invitation_path(token: join_token_for(invitation)), params: {
            name: "Jordan Patel",
            password: password
        }

        created_user = User.find_by!(email: "invitee@example.com")
        expect(response).to redirect_to(business_path(business))
        expect(session[:user_id]).to eq(created_user.id)
        expect(business.memberships.where(user: created_user, role: "employee")).to exist
        end

        it "adds an employee membership for an existing user with a valid password" do
        existing_user = User.create!(
            name: "Jordan Patel",
            email: "invitee@example.com",
            password: password
        )

        post accept_invitation_path(token: join_token_for(invitation)), params: {
            password: password
        }

        expect(response).to redirect_to(business_path(business))
        expect(session[:user_id]).to eq(existing_user.id)
        expect(business.memberships.where(user: existing_user, role: "employee")).to exist
        end

        it "renders unprocessable_content when an existing user provides a wrong password" do
        User.create!(
            name: "Adam James",
            email: "adam@example.com",
            password: password
        )

        post accept_invitation_path(token: join_token_for(invitation)), params: {
            password: "WrongPassword123!"
        }

        expect(response).to have_http_status(:unprocessable_content)
        end

        it "renders unprocessable_content when a new user fails validation" do
        post accept_invitation_path(token: join_token_for(invitation)), params: {
            name: "",
            password: "short"
        }

        expect(response).to have_http_status(:unprocessable_content)
        end

        it "returns gone if the invitation is already accepted inside the transaction" do
        allow_any_instance_of(Invitation).to receive(:accepted?).and_return(false, true)

        post accept_invitation_path(token: join_token_for(invitation)), params: {
            name: "Adam James",
            password: password
        }

        expect(response).to have_http_status(:gone)
        end
    end
end