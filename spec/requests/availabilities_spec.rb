require "rails_helper"

RSpec.describe "Weekly availability", type: :request do
  let(:business) { Business.create!(name: "Corner Cafe") }

  def member(role, name, business: self.business)
    user = User.create!(name: name, email: "#{name.parameterize}@example.com",
                        password: "secret123", password_confirmation: "secret123")
    Membership.create!(user: user, business: business, role: role)
  end

  def sign_in(membership)
    post session_path, params: { email: membership.user.email, password: "secret123" }
  end

  def add_window(day_of_week:, start_time:, end_time:)
    post business_availabilities_path(business),
         params: { availability: { day_of_week: day_of_week, start_time: start_time, end_time: end_time } }
  end

  let(:employee) { member("employee", "Sam Employee") }

  it "requires signing in" do
    get business_availabilities_path(business)

    expect(response).to redirect_to(new_session_path)
  end

  context "as an employee" do
    before { sign_in(employee) }

    it "lists my windows, Monday first" do
      employee.availabilities.create!(day_of_week: 0, start_time: "10:00", end_time: "14:00")
      employee.availabilities.create!(day_of_week: 1, start_time: "09:00", end_time: "17:00")

      get business_availabilities_path(business)

      days = Nokogiri::HTML(response.body).css("tbody tr td:first-child").map(&:text)
      expect(days).to eq(%w[Monday Sunday])
    end

    it "shows an empty state when I have no windows" do
      get business_availabilities_path(business)

      expect(response.body).to include("You haven't added any times yet")
    end

    it "adds a window" do
      expect { add_window(day_of_week: 1, start_time: "09:00", end_time: "17:00") }
        .to change { employee.availabilities.count }.by(1)

      expect(response).to redirect_to(business_availabilities_path(business))
      expect(flash[:notice]).to eq("Added Monday 9:00 AM to 5:00 PM.")
    end

    it "rejects a window that ends before it starts" do
      expect { add_window(day_of_week: 1, start_time: "17:00", end_time: "09:00") }
        .not_to change(Availability, :count)

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("End time must be after the start time")
    end

    it "rejects a window that overlaps an existing one" do
      employee.availabilities.create!(day_of_week: 1, start_time: "09:00", end_time: "17:00")

      expect { add_window(day_of_week: 1, start_time: "12:00", end_time: "20:00") }
        .not_to change(Availability, :count)

      expect(response.body).to include("This availability overlaps an existing window")
    end

    it "removes one of my windows" do
      window = employee.availabilities.create!(day_of_week: 1, start_time: "09:00", end_time: "17:00")

      delete business_availability_path(business, window)

      expect(Availability.exists?(window.id)).to be(false)
      expect(flash[:notice]).to eq("Removed Monday 9:00 AM to 5:00 PM.")
    end

    it "cannot remove a coworker's window" do
      coworker = member("employee", "Casey Coworker")
      window = coworker.availabilities.create!(day_of_week: 1, start_time: "09:00", end_time: "17:00")

      delete business_availability_path(business, window)

      expect(response).to have_http_status(:not_found)
      expect(Availability.exists?(window.id)).to be(true)
    end

    it "cannot open another business's availability page" do
      other_business = Business.create!(name: "Night Cafe")

      get business_availabilities_path(other_business)

      expect(response).to have_http_status(:not_found)
    end
  end

  it "lets a manager set their availability too" do
    sign_in(member("manager", "Morgan Manager"))

    get business_availabilities_path(business)

    expect(response).to have_http_status(:ok)
  end

  it "sends an owner back to the business page" do
    sign_in(member("owner", "Alex Owner"))

    get business_availabilities_path(business)

    expect(response).to redirect_to(business_path(business))
    expect(flash[:alert]).to eq("Only managers and employees set their availability.")
  end
end
