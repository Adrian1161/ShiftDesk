class SwapRequestsController < ApplicationController
  before_action :require_login
  before_action :set_business_and_membership

  # Shift offers from coworkers, plus the offers I have accepted.
  # Also as part of US 15 other available shifts
  def index
    business_swaps = SwapRequest.for_business(@business).soonest_first.includes(shift: :schedule_week, requester: :user)
    @offers = business_swaps.offered.where.not(requester: @membership).where("shifts.starts_at > ?", Time.current).select { |offer| @membership.available_for_shift?(offer.shift) }
    @accepted_by_me = business_swaps.accepted.where(taker: @membership)
  end

  def create
    shift = @membership.shifts.find(params[:shift_id])
    swap_request = SwapRequest.new(shift: shift, requester: @membership)

    if swap_request.save
      redirect_to business_upcoming_shifts_path(@business),
                  notice: "Your shift on #{shift_date(shift)} is offered to your coworkers."
    else
      redirect_to business_upcoming_shifts_path(@business), alert: swap_request.errors.full_messages.to_sentence
    end
  end

  def accept
    swap_request = SwapRequest.for_business(@business).find(params[:id])
    # adding if statement to method as part of US 15 to check if this fits in the availability, time off, and existing shifts
    if swap_request.offered? &&
       swap_request.requester_id != @membership.id &&
       swap_request.shift.starts_at > Time.current &&
       !@membership.available_for_shift?(swap_request.shift)
      redirect_to business_swap_requests_path(@business),
                  alert: "This shift no longer fits your availability, time off, or existing shifts."
    elsif swap_request.accept_by(@membership)
      redirect_to business_swap_requests_path(@business),
                  notice: "You accepted the shift on #{shift_date(swap_request.shift)}. " \
                    "It becomes yours once a manager approves it."
    else
      redirect_to business_swap_requests_path(@business), alert: swap_request.errors.full_messages.to_sentence
    end
  end

  private

  def set_business_and_membership
    @business = current_user.businesses.find(params[:business_id])
    @membership = @business.memberships.find_by!(user: current_user)
  end

  def shift_date(shift)
    shift.starts_at.strftime("%A, %b %-d at %-I:%M %p")
  end
end
