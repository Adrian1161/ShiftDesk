Given("{string} is also an employee of {string}") do |name, business_name|
  user = User.create!(name: name, email: "#{name.parameterize}@example.com",
                      password: "secret123", password_confirmation: "secret123")
  Membership.create!(user: user, business: Business.find_by!(name: business_name), role: "employee")
end

Given("{string} has offered the shift on {string}") do |name, date|
  membership = Membership.joins(:user).find_by!(users: { name: name })
  shift = membership.shifts.find_by!(starts_at: Date.parse(date).all_day)
  SwapRequest.create!(shift: shift, requester: membership)
end

Given("{string} has accepted the shift on {string}") do |name, date|
  taker = Membership.joins(:user).find_by!(users: { name: name })
  swap_request = SwapRequest.offered.joins(:shift).find_by!(shifts: { starts_at: Date.parse(date).all_day })
  swap_request.accept_by(taker) || raise(swap_request.errors.full_messages.to_sentence)
end
