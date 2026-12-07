class ScheduleWeeksController < ApplicationController
  before_action :require_login
  before_action :set_business
  before_action :set_schedule_week, only: [ :show, :publish ]
  before_action :require_schedule_manager, only: [ :publish, :create ]

  def index
    @schedule_weeks = visible_schedule_weeks.order(week_start: :desc)
  end

  # Starts a draft week. Any date in the week works; ScheduleWeek moves it back to that week's Monday.
  def create
    date = parse_date(params[:week_start])
    return redirect_to business_schedule_weeks_path(@business), alert: "Choose a valid date." unless date

    if date.beginning_of_week(:monday) < Date.current.beginning_of_week(:monday)
      return redirect_to business_schedule_weeks_path(@business), alert: "You can't start a week that has already ended."
    end

    schedule_week = @business.schedule_weeks.find_or_initialize_by(week_start: date.beginning_of_week(:monday))
    if schedule_week.persisted?
      redirect_to [ @business, schedule_week ], alert: "#{schedule_week} already exists."
    else
      schedule_week.save!
      redirect_to [ @business, schedule_week ], notice: "#{schedule_week} created as a draft. Add shifts, then publish it."
    end
  end

  def show
    @shifts_by_day = @schedule_week.shifts
      .includes(membership: :user)
      .chronological
      .group_by { |shift| shift.starts_at.to_date }
  end

  def publish
    if @schedule_week.publish
      redirect_to [ @business, @schedule_week ], notice: "#{@schedule_week} is published. Employees can now see it."
    else
      redirect_to [ @business, @schedule_week ], alert: "#{@schedule_week} is already published."
    end
  end

  private

  # Employees only see published weeks; managers and owners also see drafts.
  def visible_schedule_weeks
    @membership.manages_schedule? ? @business.schedule_weeks : @business.schedule_weeks.published
  end

  def set_business
    @business = current_user.businesses.find(params[:business_id])
    @membership = @business.memberships.find_by!(user: current_user)
  end

  def set_schedule_week
    @schedule_week = visible_schedule_weeks.find(params[:id])
  end

  def require_schedule_manager
    head :forbidden unless @membership.manages_schedule?
  end

  def parse_date(value)
    Date.iso8601(value.to_s)
  rescue Date::Error
    nil
  end
end
