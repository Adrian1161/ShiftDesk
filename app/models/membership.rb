class Membership < ApplicationRecord
  belongs_to :business
  belongs_to :user
  has_many :availabilities, dependent: :destroy # added as part of availability validation
  has_many :time_off_requests, dependent: :destroy
  has_many :shifts, dependent: :nullify
  has_many :offered_swap_requests, class_name: "SwapRequest", foreign_key: :requester_id, dependent: :destroy
  has_many :accepted_swap_requests, class_name: "SwapRequest", foreign_key: :taker_id, dependent: :nullify

  validates :role, inclusion: { in: %w[owner manager employee] }
  validates :hourly_rate, numericality: { greater_than_or_equal_to: 0 }
  validates :user_id, uniqueness: { scope: :business_id }

  def manages_schedule?
    role.in?(%w[owner manager])
  end

  # This belongs in Membership because it checks the employee's availability windows, time-off requests, and existing shifts together.
  def available_for_shift?(shift)
    # Availability windows currently describe times within a single day.
    return false unless shift.starts_at.to_date == shift.ends_at.to_date

    date = shift.starts_at.to_date

    # Pending and approved time off both block the offer.
    return false if time_off_requests.where(status: %w[pending approved])
                                     .where("start_date <= ? AND end_date >= ?", date, date).exists?

    # Check the user's shifts across all of their business memberships, as we do not want if the user has multiple jobs to have the shifts overlap.
    return false if Shift.joins(:membership)
                         .where(memberships: { user_id: user_id })
                         .where("shifts.starts_at < ? AND shifts.ends_at > ?", shift.ends_at, shift.starts_at)
                         .exists?

    # Compare times of day, including seconds. Adjacent windows can be combined.
    covered_until = shift.starts_at.strftime("%H:%M:%S.%N")
    shift_end = shift.ends_at.strftime("%H:%M:%S.%N")

    availabilities.where(day_of_week: shift.starts_at.wday).order(:start_time).each do |window|
      window_start = window.start_time.strftime("%H:%M:%S.%N")
      window_end = window.end_time.strftime("%H:%M:%S.%N")

      next if window_end <= covered_until
      return false if window_start > covered_until

      covered_until = window_end
      return true if covered_until >= shift_end
    end

    false
  end
end
