# Lets managers and employees list the weekly times they can work (user story 2).
# Shift offers only show shifts that fit these windows (user story 15).
class AvailabilitiesController < ApplicationController
  before_action :require_login
  before_action :set_business_and_membership
  before_action :require_staff

  def index
    @availability = @membership.availabilities.new
    load_windows
  end

  def create
    @availability = @membership.availabilities.new(availability_params)

    if @availability.save
      redirect_to business_availabilities_path(@business),
                  notice: "Added #{helpers.availability_window(@availability)}."
    else
      load_windows
      render :index, status: :unprocessable_content
    end
  end

  def destroy
    availability = @membership.availabilities.find(params[:id])
    availability.destroy!
    redirect_to business_availabilities_path(@business),
                notice: "Removed #{helpers.availability_window(availability)}."
  end

  private

  def set_business_and_membership
    @business = current_user.businesses.find(params[:business_id])
    @membership = @business.memberships.find_by!(user: current_user)
  end

  # Owners don't work shifts, so they have no availability to set.
  def require_staff
    return unless @membership.role == "owner"

    redirect_to @business, alert: "Only managers and employees set their availability."
  end

  # Saved windows only (not the unsaved one in the form), Monday first, the way a work week is read.
  def load_windows
    @windows = Availability.where(membership: @membership)
                           .sort_by { |window| [ (window.day_of_week - 1) % 7, window.start_time ] }
  end

  def availability_params
    params.require(:availability).permit(:day_of_week, :start_time, :end_time)
  end
end
