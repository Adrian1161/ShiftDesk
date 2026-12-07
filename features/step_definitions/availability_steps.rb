Given("{string} has their availability page open") do |name|
  step %(I am signed in as "#{name}")
  within("nav[aria-label='Main']") { click_link "My availability" }
end

When("I go to the availability page for {string}") do |business_name|
  visit business_availabilities_path(Business.find_by!(name: business_name))
end

When("I add availability on {string} from {string} to {string}") do |day, from, to|
  select day, from: "Day"
  fill_in "From", with: from
  fill_in "To", with: to
  click_button "Add time"
end

Then("my weekly times should list {string} from {string} to {string}") do |day, from, to|
  within("table") do
    expect(page).to have_css("tbody tr", text: "#{day} #{from} #{to}")
  end
end
