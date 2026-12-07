class TimeOffRequestsController < ApplicationController
  before_action :require_login
  before_action :load_memberships, only: [ :new, :create ]
  before_action :set_time_off_request, only: [ :approve, :deny ]
  before_action :set_own_request, only: [ :edit, :update, :cancel ]
  before_action :require_pending_request, only: [ :edit, :update, :cancel ]

  rescue_from ActiveRecord::StaleObjectError, with: :handle_stale_request

  def index
    manager_business_ids = current_user.memberships.where(role: "manager").select(:business_id)

    @time_off_requests = TimeOffRequest
                           .includes(membership: [ :user, :business ], reviewed_by: :user)
                           .where(
                             "time_off_requests.membership_id IN (?) OR memberships.business_id IN (?)",
                             current_user.memberships.select(:id),
                             manager_business_ids
                           )
                           .references(:membership)
                           .order(created_at: :desc)
  end

  # loads the current user's memberships with their associated businesses
  def new
    @time_off_request = TimeOffRequest.new
  end

  def create
    membership = current_user.memberships.find_by(id: request_params[:membership_id])
    # creates a new time-off request
    @time_off_request = TimeOffRequest.new(
      start_date: request_params[:start_date],
      end_date: request_params[:end_date],
      membership: membership
    )
    # confirms that the time-off request was saved
    if @time_off_request.save
      redirect_to membership.business, notice: "Time-off request submitted."
    else
      render :new, status: :unprocessable_content
    end
  end

  def edit
  end

  def update
    if @time_off_request.update(update_params)
      redirect_to time_off_requests_path, notice: "Time-off request updated."
    else
      render :edit, status: :unprocessable_content
    end
  end

  def cancel
    @time_off_request.update!(status: "cancelled")
    redirect_to time_off_requests_path, notice: "Time-off request cancelled."
  end

  def approve
    reviewer = reviewer_membership_for(@time_off_request)
    @time_off_request.approve!(reviewer)
    redirect_to time_off_requests_path, notice: "Time-off request approved."
  rescue ActiveRecord::RecordInvalid, ArgumentError => e
    handle_review_error(e)
  end

  def deny
    reviewer = reviewer_membership_for(@time_off_request)
    @time_off_request.deny!(reviewer)
    redirect_to time_off_requests_path, notice: "Time-off request denied."
  rescue ArgumentError => e
    handle_review_error(e)
  end

  private

  # loads the current user's memberships with their associated businesses
  def load_memberships
    @memberships = current_user.memberships.includes(:business)
  end

  def set_time_off_request
    @time_off_request = TimeOffRequest.find(params[:id])
  end

  def reviewer_membership_for(request)
    current_user.memberships.find_by(business_id: request.membership&.business_id, role: "manager")
  end

  def handle_review_error(error)
    @conflicting_request = @time_off_request

    if error.is_a?(ArgumentError) && @time_off_request.errors.empty?
      @time_off_request.errors.add(:base, error.message)
    end

    load_index_requests
    render :index, status: :unprocessable_content
  end

  def load_index_requests
    employee_membership_ids = current_user.memberships.pluck(:id)
    manager_business_ids = current_user.memberships.where(role: "manager").pluck(:business_id)

    @time_off_requests = TimeOffRequest
                           .includes(membership: [ :user, :business ], reviewed_by: :user)
                           .where(
                             "time_off_requests.membership_id IN (?) OR memberships.business_id IN (?)",
                             employee_membership_ids.presence || [ -1 ],
                             manager_business_ids.presence || [ -1 ]
                           ).references(:membership).order(created_at: :desc)
  end

  # it is defining what elements are allowed to be submitted in the request
  def request_params
    params.require(:time_off_request).permit(:membership_id, :start_date, :end_date)
  end

  def set_own_request
    @time_off_request = TimeOffRequest
                          .where(membership_id: current_user.memberships.select(:id))
                          .find(params[:id])
  end

  def require_pending_request
    return if @time_off_request.pending?

    redirect_to time_off_requests_path, alert: "Only pending requests can be edited or cancelled."
  end

  def handle_stale_request
    redirect_to time_off_requests_path, alert: "This request has changed. Please check its current status."
  end

  def update_params
    params.require(:time_off_request).permit(:start_date, :end_date, :lock_version)
  end
end
