class SwapRequest < ApplicationRecord
  belongs_to :shift
  belongs_to :requester, class_name: "Membership"
  belongs_to :taker, class_name: "Membership", optional: true

  # offered: waiting for a coworker; accepted: waiting for a manager (approved/rejected are set by a manager).
  enum :status, { offered: "offered", accepted: "accepted", approved: "approved", rejected: "rejected" },
       default: :offered, validate: true

  UNRESOLVED_STATUSES = %w[offered accepted].freeze

  # Swaps still in progress: waiting for a coworker or for a manager.
  scope :unresolved, -> { where(status: UNRESOLVED_STATUSES) }
  scope :for_business, ->(business) { joins(shift: :schedule_week).where(schedule_weeks: { business_id: business.id }) }
  scope :soonest_first, -> { joins(:shift).order("shifts.starts_at") }

  validate :shift_can_be_offered, on: :create
  validate :shift_has_no_other_unresolved_swap, on: :create
  validate :no_overlapping_shifts_when_approved

  # A coworker takes the shift, pending manager approval. The shift itself is not reassigned yet.
  def accept_by(membership)
    if !offered?
      errors.add(:base, "This shift is no longer up for grabs.")
    elsif membership == requester
      errors.add(:base, "You cannot accept your own shift.")
    elsif membership.business_id != requester.business_id
      errors.add(:base, "You can only accept shifts at your own business.")
    elsif shift.starts_at <= Time.current
      errors.add(:base, "This shift has already started.")
    else
      return update(status: :accepted, taker: membership)
    end
    false
  end

  def approve!(reviewer)
    validate_reviewer!(reviewer)
    validate_awaiting_approval!

    transaction do
      update!(status: :approved)
      shift.update!(membership: taker)
    end
  end

  def overlapping_shifts
    return Shift.none if taker_id.blank? || shift.blank?

    Shift.where(membership_id: taker_id)
         .where.not(id: shift.id)
         .where("starts_at < ? AND ends_at > ?", shift.ends_at, shift.starts_at)
         .order(:starts_at)
  end

  private

  # Owners run the schedule too, so they can review swaps like managers (same rule as the approvals page).
  def validate_reviewer!(reviewer)
    unless reviewer.is_a?(Membership) &&
           reviewer.business_id == shift&.schedule_week&.business_id &&
           reviewer.manages_schedule?
      raise ArgumentError, "Only a manager or owner in the same business can review this swap request"
    end
  end

  def validate_awaiting_approval!
    unless accepted? && taker.present?
      errors.add(:base, "This swap request is not awaiting approval.")
      raise ActiveRecord::RecordInvalid, self
    end
  end

  def no_overlapping_shifts_when_approved
    return unless approved?

    conflicts = overlapping_shifts
    return if conflicts.empty?

    conflict_summary = conflicts.map do |conflict|
      "#{conflict.starts_at.strftime('%Y-%m-%d %H:%M')} - #{conflict.ends_at.strftime('%Y-%m-%d %H:%M')}"
    end.join(", ")

    errors.add(
      :base,
      "Cannot approve swap request due to overlapping assigned shifts: #{conflict_summary}"
    )
  end

  def shift_can_be_offered
    return if shift.blank? || requester.blank?

    if shift.membership_id != requester.id
      errors.add(:shift, "must be one of your own shifts")
    elsif !shift.schedule_week.published?
      errors.add(:shift, "must be in a published schedule")
    elsif shift.starts_at <= Time.current
      errors.add(:shift, "has already started")
    end
  end

  def shift_has_no_other_unresolved_swap
    return if shift.blank?

    errors.add(:shift, "is already offered to your coworkers") if SwapRequest.unresolved.exists?(shift: shift)
  end
end
