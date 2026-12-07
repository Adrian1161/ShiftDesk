class TimeOffRequest < ApplicationRecord
  STATUSES = [ "pending", "approved", "denied", "cancelled" ].freeze

  belongs_to :membership
  belongs_to :reviewed_by, class_name: "Membership", optional: true

  validates :start_date, :end_date, presence: true
  validates :status, presence: true, inclusion: { in: STATUSES }

  validate :dates_cannot_be_in_the_past, if: :dates_changed?
  validate :end_date_cannot_be_before_start_date
  validate :no_overlapping_shifts_when_approved

  def pending?
    status == "pending"
  end

  def approved?
    status == "approved"
  end

  def denied?
    status == "denied"
  end

  def overlapping_shifts
    return Shift.none if membership_id.blank? || start_date.blank? || end_date.blank?

    window_start = start_date.beginning_of_day
    window_end = end_date.end_of_day

    Shift.where(membership_id: membership_id)
         .where("starts_at < ? AND ends_at > ?", window_end, window_start)
         .order(:starts_at)
  end

  def approve!(reviewer)
    review!("approved", reviewer)
  end

  def deny!(reviewer)
    review!("denied", reviewer)
  end

  private

  def review!(target_status, reviewer)
    validate_reviewer!(reviewer)
    raise ArgumentError, "Only pending requests can be reviewed" unless pending?

    transaction do
      self.status = target_status
      self.reviewed_by = reviewer
      self.reviewed_at = Time.current
      save!
    end
  end

  def validate_reviewer!(reviewer)
    unless reviewer.is_a?(Membership) && reviewer.business_id == membership&.business_id && reviewer.role == "manager"
      raise ArgumentError, "Only a manager in the same business can review this request"
    end
  end

  def dates_cannot_be_in_the_past
    if start_date.present? && start_date < Date.current
      errors.add(:start_date, "cannot be in the past")
    end

    if end_date.present? && end_date < Date.current
      errors.add(:end_date, "cannot be in the past")
    end
  end

  def dates_changed?
    new_record? || will_save_change_to_start_date? || will_save_change_to_end_date?
  end

  def end_date_cannot_be_before_start_date
    return if start_date.blank? || end_date.blank?

    if end_date < start_date
      errors.add(:end_date, "cannot be before the start date")
    end
  end

  def no_overlapping_shifts_when_approved
    return unless approved?

    conflicts = overlapping_shifts
    return if conflicts.empty?

    conflict_summary = conflicts.map do |shift|
      "#{shift.starts_at.strftime('%Y-%m-%d %H:%M')} - #{shift.ends_at.strftime('%Y-%m-%d %H:%M')}"
    end.join(", ")

    errors.add(
      :base,
      "Cannot approve time-off request due to overlapping assigned shifts: #{conflict_summary}"
    )
  end
end
