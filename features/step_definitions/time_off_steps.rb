Given("{string} has a pending time-off request from {string} to {string}") do |employee_name, start_date, end_date|
    user = User.find_by!(name: employee_name)
    membership = user.memberships.first!
    TimeOffRequest.create!(
        membership: membership,
        start_date: Date.iso8601(start_date),
        end_date: Date.iso8601(end_date),
        status: "pending"
    )
end

When("I visit the time-off requests page") do
    visit time_off_requests_path
end

When("I select {string} from {string}") do |option, field|
    select option, from: field
end

When("I fill in {string} with {string}") do |field, value|
    fill_in field, with: value
end

When("I press {string} for {string}'s time-off request") do |button_label, employee_name|
    within("tbody tr", text: employee_name) do
        click_button button_label
    end
end

Then("I should see a time-off request for {string} from {string} to {string} with status {string}") do |employee_name, start_date, end_date, status|
    within("tbody tr", text: employee_name) do
        # The page shows dates like "Dec 15, 2026"; the feature writes them as 2026-12-15.
        shown = ->(date) { Date.iso8601(date).strftime("%b %-d, %Y") }
        assert_text "#{shown.(start_date)} to #{shown.(end_date)}"
        assert_text status
    end
end
