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
end
