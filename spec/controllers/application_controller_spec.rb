require "rails_helper"

RSpec.describe ApplicationController, type: :controller do
    controller do
        before_action :authorize_manager

        def index
        head :ok
        end
    end

    let(:manager) { double("User", manager?: true) }
    let(:employee) { double("User", manager?: false) }

    it "blocks users who are not managers" do
        allow(controller).to receive(:current_user).and_return(employee)
        get :index
        expect(response).to redirect_to(root_path)
        expect(flash[:alert]).to eq("Unauthorized")
    end

    it "allows users who are managers" do
        allow(controller).to receive(:current_user).and_return(manager)
        get :index
        expect(response).to have_http_status(:ok)
    end
end