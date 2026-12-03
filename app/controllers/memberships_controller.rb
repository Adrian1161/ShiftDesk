class MembershipsController < ApplicationController
  before_action :require_login
  before_action :set_business
  before_action :require_owner
  before_action :set_membership

  def update
    if @membership.role == "owner"
      return redirect_to @business, alert: "The owner role cannot be changed here."
    end

    requested_role = params.require(:membership)[:role].to_s
    unless requested_role.in?(%w[manager employee])
      return redirect_to @business, alert: "Choose employee or manager role."
    end

    @membership.role = requested_role
    @membership.hourly_rate = params.require(:membership).permit(:hourly_rate)[:hourly_rate]
    if @membership.save
      redirect_to @business, notice: "Employee updated."
    else
      redirect_to @business, alert: @membership.errors.full_messages.to_sentence
    end
  end

  def destroy
    if @membership.role == "owner"
      redirect_to @business, alert: "You cannot remove the owner."
    else
      @membership.destroy!
      redirect_to @business, notice: "Employee removed. Their shifts are now unassigned."
    end
  end

  private

  def set_business
    @business = current_user.businesses.find(params[:business_id])
  end

  def require_owner
    head :forbidden unless @business.memberships.exists?(user: current_user, role: "owner")
  end

  def set_membership
    @membership = @business.memberships.find(params[:id])
  end
end
