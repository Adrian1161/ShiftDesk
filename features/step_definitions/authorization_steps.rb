When("I go to the pending swap approvals for {string}") do |business_name|
  visit business_swap_approvals_path(Business.find_by!(name: business_name))
end

# Pages for a business you don't belong to answer "not found", so they don't even confirm it exists.
Then("I should see a not found response") do
  expect(page.status_code).to eq(404)
end
