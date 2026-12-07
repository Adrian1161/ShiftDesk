require "rails_helper"

RSpec.describe "Shared layout and navigation", type: :request do
  let(:business) { Business.create!(name: "Corner Cafe") }

  def member(role, name, business: self.business)
    user = User.create!(name: name, email: "#{name.parameterize}@example.com",
                        password: "secret123", password_confirmation: "secret123")
    Membership.create!(user: user, business: business, role: role)
  end

  def sign_in(membership)
    post session_path, params: { email: membership.user.email, password: "secret123" }
  end

  # The links inside the main navigation bar, as [text, href] pairs.
  def nav_links
    nav = Nokogiri::HTML(response.body).at_css("nav[aria-label='Main']")
    nav.css("a").map { |link| [ link.text.strip, link["href"] ] }
  end

  def nav_labels
    nav_links.map(&:first)
  end

  describe "accessible page structure" do
    it "has a language, a skip link, and header, navigation and main landmarks" do
      get new_session_path
      page = Nokogiri::HTML(response.body)

      expect(page.at_css("html")["lang"]).to eq("en")
      expect(page.at_css("a.skip-link")["href"]).to eq("#main-content")
      expect(page.at_css("header nav[aria-label='Main']")).to be_present
      expect(page.at_css("main#main-content")).to be_present
      expect(page.at_css("footer")).to be_present
    end

    it "gives each page its own title" do
      membership = member("owner", "Alex Owner")
      get new_session_path
      sign_in_title = Nokogiri::HTML(response.body).title

      sign_in(membership)
      get business_schedule_weeks_path(business)
      schedules_title = Nokogiri::HTML(response.body).title

      expect(sign_in_title).to eq("Sign in · ShiftDesk")
      expect(schedules_title).to eq("Schedules · Corner Cafe · ShiftDesk")
    end
  end

  describe "navigation by role" do
    it "offers registering and signing in when signed out" do
      get new_session_path

      expect(nav_labels).to eq([ "Register a business", "Sign in" ])
    end

    it "shows an employee their own pages but not the owner's" do
      sign_in(member("employee", "Sam Employee"))
      follow_redirect!

      expect(nav_labels).to eq([ "Home", "My upcoming shifts", "Shift offers", "My availability", "Schedules",
                                 "Request time off", "Time-off requests" ])
      expect(response.body).to include("Signed in as Sam Employee", "Sign out")
    end

    it "shows a manager an employee's pages plus swap approvals" do
      sign_in(member("manager", "Morgan Manager"))
      follow_redirect!

      expect(nav_labels).to eq([ "Home", "My upcoming shifts", "Shift offers", "My availability", "Schedules",
                                 "Pending swap approvals", "Request time off", "Time-off requests" ])
    end

    it "shows an owner the pages for running the business" do
      sign_in(member("owner", "Alex Owner"))
      follow_redirect!

      expect(nav_labels).to eq([ "Home", "Schedules", "Pending swap approvals",
                                 "Invite an employee", "Weekly labor summary" ])
    end

    it "links to the business the person belongs to" do
      sign_in(member("employee", "Sam Employee"))

      get business_schedule_weeks_path(business)

      expect(nav_links).to include([ "Schedules", business_schedule_weeks_path(business) ])
      expect(nav_links).to include([ "Home", business_path(business) ])
    end

    it "marks the current page for screen readers" do
      sign_in(member("employee", "Sam Employee"))

      get business_upcoming_shifts_path(business)

      current = Nokogiri::HTML(response.body).css("nav[aria-label='Main'] a[aria-current='page']")
      expect(current.map(&:text)).to eq([ "My upcoming shifts" ])
    end

    it "shows only the current business's role when someone belongs to two businesses" do
      employee = member("employee", "Sam Employee")
      other_business = Business.create!(name: "Night Cafe")
      Membership.create!(user: employee.user, business: other_business, role: "owner")
      sign_in(employee)

      get business_path(other_business)
      expect(nav_labels).to include("Invite an employee")

      get business_path(business)
      expect(nav_labels).not_to include("Invite an employee")
    end
  end

  describe "success and error messages" do
    it "welcomes the person after signing in" do
      sign_in(member("employee", "Sam Employee"))
      follow_redirect!

      expect(response.body).to include("Welcome back, Sam Employee.")
      expect(Nokogiri::HTML(response.body).at_css("[role='status']").text).to include("Welcome back")
    end

    it "confirms signing out" do
      sign_in(member("employee", "Sam Employee"))

      delete session_path
      follow_redirect!

      expect(response.body).to include("You have signed out.")
      expect(nav_labels).to eq([ "Register a business", "Sign in" ])
    end

    it "shows errors as alerts" do
      post session_path, params: { email: "nobody@example.com", password: "wrong" }

      expect(Nokogiri::HTML(response.body).at_css("[role='alert']").text).to include("Invalid email or password.")
    end
  end
end
