# frozen_string_literal: true

require_relative "../../spec/rails_helper"

RSpec.describe TimeOffRequest, type: :model do
  let(:user) do
    User.create!(
      name: "Alex",
      email: "alex@example.com",
      password: "password123"
    )
  end

  let(:business) { Business.create!(name: "ShiftDesk") }

  let(:membership) do
    Membership.create!(user: user, business: business, role: "employee")
  end

  def build_request(**changes)
    TimeOffRequest.new(
      {
        membership: membership,
        start_date: Date.current + 1,
        end_date: Date.current + 3
      }.merge(changes)
    )
  end

  it "accepts a valid future date range" do
    expect(build_request).to be_valid
  end

  it "accepts a one-day request starting today" do
    request = build_request(start_date: Date.current, end_date: Date.current)

    expect(request).to be_valid
  end

  it "rejects an end date before the start date" do
    request = build_request(
      start_date: Date.current + 3,
      end_date: Date.current + 1
    )

    expect(request).not_to be_valid
    expect(request.errors[:end_date]).to include("cannot be before the start date")
  end

  it "rejects a start date in the past" do
    request = build_request(start_date: Date.current - 1)

    expect(request).not_to be_valid
    expect(request.errors[:start_date]).to include("cannot be in the past")
  end

  it "rejects an end date in the past" do
    request = build_request(end_date: Date.current - 1)

    expect(request).not_to be_valid
    expect(request.errors[:end_date]).to include("cannot be in the past")
  end

  it "requires both dates" do
    expect(build_request(start_date: nil)).not_to be_valid
    expect(build_request(end_date: nil)).not_to be_valid
  end
end

RSpec.describe "Manager Approve Deny Time Off", type: :model do
  let(:manager) do
    User.create!(
      name: "John",
      email: "John@doe.com",
      password: "password123"
    )
  end

  let(:employee) do
    User.create!(
      name: "Jane",
      email: "Jane@calamity.com",
      password: "password123"
    )
  end

  let(:other_manager) do
    User.create!(
      name: "Jean-Luc",
      email: "Jeanluc@picard.com",
      password: "password123"
    )
  end

  let(:other_employee) do
    User.create!(
      name: "Will",
      email: "will@riker.com",
      password: "password123"
    )
  end

  let(:business) { Business.create!(name: "John's Does") }
  let(:other_business) { Business.create!(name: "Enterprise") }

  let(:membership_manager) do
    Membership.create!(user: manager, business: business, role: "manager")
  end
  let(:membership_employee) do
    Membership.create!(user: employee, business: business, role: "employee")
  end
  let(:membership_other_manager) do
    Membership.create!(user: other_manager, business: other_business, role: "manager")
  end
  let(:membership_other_employee) do
    Membership.create!(user: other_employee, business: other_business, role: "employee")
  end

  let(:schedule_week) do
    ScheduleWeek.create!(
      business: business,
      week_start: Date.new(2026, 12, 7),
      status: "draft"
    )
  end

  let!(:existing_shift) do
    Shift.create!(
      schedule_week: schedule_week,
      membership: membership_employee,
      starts_at: Time.zone.parse("2026-12-08 08:00:00"),
      ends_at: Time.zone.parse("2026-12-08 18:00:00")
    )
  end

  def build_request(**changes)
    TimeOffRequest.new(
      {
        membership: membership_employee,
        status: "pending",
        start_date: Date.new(2026, 12, 10),
        end_date: Date.new(2026, 12, 12)
      }.merge(changes)
    )
  end

  it "marks a valid request as 'approved' when manager approves it" do
    request = build_request.tap(&:save!)

    request.approve!(membership_manager)

    expect(request.reload.status).to eq("approved")
    expect(request.reviewed_by).to eq(membership_manager)
    expect(request.reviewed_at).to be_present
  end

  it "marks a request as 'denied' when manager denies it" do
    request = build_request.tap(&:save!)

    request.deny!(membership_manager)

    expect(request.reload.status).to eq("denied")
    expect(request.reviewed_by).to eq(membership_manager)
    expect(request.reviewed_at).to be_present
  end

  it "approves a request when the employee has no shifts in the requested range" do
    request = build_request(
      start_date: Date.new(2026, 12, 10),
      end_date: Date.new(2026, 12, 12)
    ).tap(&:save!)

    expect { request.approve!(membership_manager) }.not_to raise_error
    expect(request.reload.status).to eq("approved")
  end

  it "approves a request when only another employee has a shift in the requested range" do
    other_week = ScheduleWeek.create!(
      business: other_business,
      week_start: Date.new(2026, 12, 7),
      status: "draft"
    )
    Shift.create!(
      schedule_week: other_week,
      membership: membership_other_employee,
      starts_at: Time.zone.parse("2026-12-11 09:00:00"),
      ends_at: Time.zone.parse("2026-12-11 17:00:00")
    )

    request = build_request(
      start_date: Date.new(2026, 12, 10),
      end_date: Date.new(2026, 12, 12)
    ).tap(&:save!)

    expect { request.approve!(membership_manager) }.not_to raise_error
    expect(request.reload.status).to eq("approved")
  end

  it "blocks approval and lists conflicting shifts when request overlaps assigned shifts" do
    request = build_request(
      start_date: Date.new(2026, 12, 8),
      end_date: Date.new(2026, 12, 9)
    ).tap(&:save!)

    expect { request.approve!(membership_manager) }.to raise_error(ActiveRecord::RecordInvalid)
    expect(request.reload.status).to eq("pending")
    expect(request.errors[:base].join(" ")).to include("2026-12-08 08:00 - 2026-12-08 18:00")
  end

  it "lists all conflicting shifts when multiple shifts overlap the requested range" do
    second_shift = Shift.create!(
      schedule_week: schedule_week,
      membership: membership_employee,
      starts_at: Time.zone.parse("2026-12-09 10:00:00"),
      ends_at: Time.zone.parse("2026-12-09 16:00:00")
    )

    request = build_request(
      start_date: Date.new(2026, 12, 8),
      end_date: Date.new(2026, 12, 10)
    ).tap(&:save!)

    expect { request.approve!(membership_manager) }.to raise_error(ActiveRecord::RecordInvalid)
    expect(request.reload.status).to eq("pending")

    error_text = request.errors[:base].join(" ")
    expect(error_text).to include("2026-12-08 08:00 - 2026-12-08 18:00")
    expect(error_text).to include(second_shift.starts_at.strftime("%Y-%m-%d %H:%M"))
  end

  it "allows a manager to deny a request even when it overlaps an assigned shift" do
    request = build_request(
      start_date: Date.new(2026, 12, 8),
      end_date: Date.new(2026, 12, 9)
    ).tap(&:save!)

    request.deny!(membership_manager)

    expect(request.reload.status).to eq("denied")
  end

  it "prevents a manager from another business from approving a request" do
    request = build_request.tap(&:save!)

    expect { request.approve!(membership_other_manager) }.to raise_error(ArgumentError)
    expect(request.reload.status).to eq("pending")
  end

  it "prevents a manager from another business from denying a request" do
    request = build_request.tap(&:save!)

    expect { request.deny!(membership_other_manager) }.to raise_error(ArgumentError)
    expect(request.reload.status).to eq("pending")
  end

  it "prevents a non-manager employee from approving or denying a request" do
    request = build_request.tap(&:save!)

    expect { request.approve!(membership_employee) }.to raise_error(ArgumentError)
    expect { request.deny!(membership_employee) }.to raise_error(ArgumentError)
    expect(request.reload.status).to eq("pending")
  end
end
