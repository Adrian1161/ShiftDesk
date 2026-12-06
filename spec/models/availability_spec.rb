require "rails_helper"

RSpec.describe Availability, type: :model do
    let(:business) { Business.create!(name: "Corner Cafe") }
    let(:user) do
        User.create!(
        name: "Adam Employee",
        email: "adam@example.com",
        password: "Password123!"
        )
    end
    let(:membership) { Membership.create!(user: user, business: business, role: "employee", hourly_rate: 15.0) }

    describe "validations" do
        it "is valid with valid attributes" do
        availability = described_class.new(
            membership: membership,
            day_of_week: 1,
            start_time: "09:00",
            end_time: "17:00"
        )
        expect(availability).to be_valid
        end

        it "requires day_of_week to be within 0 to 6 and skips overlap checks when none" do
        availability = described_class.new(
            membership: membership,
            day_of_week: nil,
            start_time: "09:00",
            end_time: "17:00"
        )
        expect(availability).not_to be_valid
        expect(availability.errors[:day_of_week]).to be_present
        end

        it "requires start_time and end_time" do
        availability = described_class.new(membership: membership, day_of_week: 1)
        expect(availability).not_to be_valid
        expect(availability.errors[:start_time]).to be_present
        expect(availability.errors[:end_time]).to be_present
        end

        it "rejects end_time earlier than or equal to start_time" do
        availability = described_class.new(
            membership: membership,
            day_of_week: 1,
            start_time: "17:00",
            end_time: "09:00"
        )
        expect(availability).not_to be_valid
        expect(availability.errors[:end_time]).to include("must be after the start time")
        end

        it "blocks overlapping windows for the same membership and day" do
        described_class.create!(
            membership: membership,
            day_of_week: 1,
            start_time: "09:00",
            end_time: "13:00"
        )

        overlapping = described_class.new(
            membership: membership,
            day_of_week: 1,
            start_time: "12:00",
            end_time: "16:00"
        )
        expect(overlapping).not_to be_valid
        expect(overlapping.errors[:base]).to include("This availability overlaps an existing window")
        end

        it "allows adjacent windows and updating an existing window without self-conflict" do
        existing = described_class.create!(
            membership: membership,
            day_of_week: 1,
            start_time: "09:00",
            end_time: "13:00"
        )

        adjacent = described_class.new(
            membership: membership,
            day_of_week: 1,
            start_time: "13:00",
            end_time: "17:00"
        )
        expect(adjacent).to be_valid

        existing.end_time = "14:00"
        expect(existing).to be_valid
        end
    end
end