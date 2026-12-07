When("I follow {string} for {string}'s time-off request") do |link, employee_name|
  within("tbody tr", text: employee_name) do
    click_link link
  end
end

Then("I should not see edit or cancel actions for {string}'s time-off request") do |employee_name|
  within("tbody tr", text: employee_name) do
    expect(page).not_to have_link("Edit")
    expect(page).not_to have_button("Cancel request")
  end
end
