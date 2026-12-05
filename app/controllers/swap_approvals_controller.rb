
class SwapApprovalsController < ApplicationController
  before_action :require_login
  before_action :set_business_and_membership
  before_action :require_manager

  def index
    business_swaps = SwapRequest.for_business(@business).soonest_first

    @pending_approvals = business_swaps.accepted
  end

  def approve
    swap_request = SwapRequest.for_business(@business).find(params[:id])

    if swap_request.accepted? && swap_request.taker.present?
      swap_request.approve!(@membership)
      redirect_to business_swap_approvals_path(@business), notice: "Swap request approved successfully."
    else
      redirect_to business_swap_approvals_path(@business), alert: "This swap request is no longer awaiting approval."
    end
  rescue ActiveRecord::RecordInvalid => e
    error_message = swap_request.errors[:base].presence&.to_sentence || "Unable to approve this swap request."
    redirect_to business_swap_approvals_path(@business), alert: error_message
  rescue ArgumentError => e
    redirect_to business_swap_approvals_path(@business), alert: e.message
  end

  def reject
    swap_request = SwapRequest.for_business(@business).find(params[:id])

    if swap_request.accepted? && swap_request.taker.present?
      swap_request.update!(status: :rejected)
      redirect_to business_swap_approvals_path(@business), notice: "Swap request rejected successfully."
    else
      redirect_to business_swap_approvals_path(@business), alert: "This swap request is no longer awaiting approval."
    end
  rescue ActiveRecord::RecordInvalid
    redirect_to business_swap_approvals_path(@business), alert: "Unable to reject this swap request."
  end

    #     ActiveRecord::Base.transaction do
    #       swap_request.update!(status: :approved)
    #       swap_request.shift.update!(membership: swap_request.taker)
    #     end

    #     redirect_to business_swap_approvals_path(@business),
    #                 notice: "Swap request approved successfully."
    #   else
    #     redirect_to business_swap_approvals_path(@business),
    #                 alert: "This swap request is no longer awaiting approval."
    #   end
    # rescue ActiveRecord::RecordInvalid
    #   redirect_to business_swap_approvals_path(@business),
    #               alert: "Unable to approve this swap request."
    # end

    # def reject
    #   swap_request = SwapRequest.for_business(@business).find(params[:id])

    #   if swap_request.accepted? && swap_request.taker.present?
    #     swap_request.update!(status: :rejected)

    #     redirect_to business_swap_approvals_path(@business),
    #                 notice: "Swap request rejected successfully."
    #   else
    #     redirect_to business_swap_approvals_path(@business),
    #                 alert: "This swap request is no longer awaiting approval."
    #   end
    # rescue ActiveRecord::RecordInvalid
    #   redirect_to business_swap_approvals_path(@business),
    #               alert: "Unable to reject this swap request."
    # end

    private

    def set_business_and_membership
        @business = current_user.businesses.find(params[:business_id])
        @membership = @business.memberships.find_by!(user: current_user)
    end
    def require_manager
        redirect_to root_path, alert: "You are not authorized to access this page" unless
            @membership.manages_schedule?
    end
end
