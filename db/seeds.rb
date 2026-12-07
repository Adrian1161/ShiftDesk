# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

# Demo data for trying out schedules in development. Every demo account's password is "password123".
# To load it on Heroku too (e.g. for a demo): heroku run "SEED_DEMO_DATA=true bin/rails db:seed"
if Rails.env.development? || ENV["SEED_DEMO_DATA"] == "true"
  business = Business.find_or_create_by!(name: "Corner Cafe")

  members = {
    "Alex Owner" => "owner",
    "Morgan Manager" => "manager",
    "Sam Employee" => "employee"
  }.to_h do |name, role|
    user = User.find_or_create_by!(email: "#{name.split.last.downcase}@example.com") do |new_user|
      new_user.name = name
      new_user.password = "password123"
    end
    [ role, business.memberships.find_or_create_by!(user: user) { |membership| membership.role = role } ]
  end

  # Weekday availability (8 AM to 6 PM) for the staff, so shift offers between them show up.
  members.values_at("manager", "employee").each do |membership|
    (1..5).each do |wday|
      membership.availabilities.find_or_create_by!(day_of_week: wday, start_time: "08:00", end_time: "18:00")
    end
  end

  week = business.schedule_weeks.find_or_create_by!(week_start: Date.current.next_week)
  if week.shifts.none?
    week.days.first(5).each do |day|
      week.shifts.create!(membership: members["employee"], starts_at: day.in_time_zone.change(hour: 9),
                          ends_at: day.in_time_zone.change(hour: 17))
    end
  end

  puts "Seeded #{business.name}. Sign in as manager@example.com or employee@example.com (password123)."
end
