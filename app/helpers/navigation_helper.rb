module NavigationHelper
  EVERYONE = %w[owner manager employee].freeze
  STAFF = %w[manager employee].freeze
  SCHEDULERS = %w[owner manager].freeze

  # Links for the main navigation bar, filtered to the signed-in person's role at the current business.
  # To add a page, add one entry with the roles that may use it.
  def navigation_links
    return [ [ "Register a business", new_business_path ], [ "Sign in", new_session_path ] ] unless current_user

    business = navigation_business
    membership = business && business.memberships.find_by(user: current_user)
    return [] unless membership

    [
      { label: "Home", path: business_path(business), roles: EVERYONE },
      { label: "My upcoming shifts", path: business_upcoming_shifts_path(business), roles: STAFF },
      { label: "Shift offers", path: business_swap_requests_path(business), roles: STAFF },
      { label: "My availability", path: business_availabilities_path(business), roles: STAFF },
      { label: "Schedules", path: business_schedule_weeks_path(business), roles: EVERYONE },
      { label: "Pending swap approvals", path: business_swap_approvals_path(business), roles: SCHEDULERS },
      { label: "Request time off", path: new_time_off_request_path, roles: STAFF },
      # Employees see their own requests here; managers also review their team's.
      { label: "Time-off requests", path: time_off_requests_path, roles: STAFF },
      { label: "Invite an employee", path: new_business_invitation_path(business), roles: %w[owner] },
      { label: "Weekly labor summary", path: business_labor_summary_path(business), roles: %w[owner] }
    ].select { |link| link[:roles].include?(membership.role) }.map { |link| link.values_at(:label, :path) }
  end

  # The business whose pages the navigation links to: the one being viewed, or else the person's first.
  def navigation_business
    return unless current_user

    viewed = @business if @business.is_a?(Business) && @business.persisted?
    viewed && current_user.businesses.include?(viewed) ? viewed : current_user.businesses.first
  end
end
