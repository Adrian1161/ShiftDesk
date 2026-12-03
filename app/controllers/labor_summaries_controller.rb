class LaborSummariesController < ApplicationController
  before_action :require_login
  before_action :set_business
  before_action :require_owner

  def show
    @week_start = selected_week_start
    @schedule_week = @business.schedule_weeks.published.find_by(week_start: @week_start)
    return unless @schedule_week

    shifts_by_member = @schedule_week.shifts.where.not(membership_id: nil).group_by(&:membership_id)
    @rows = @business.memberships.includes(:user).sort_by { |membership| membership.user.name.downcase }.map do |membership|
      hours = shifts_by_member.fetch(membership.id, []).sum do |shift|
        BigDecimal((shift.ends_at - shift.starts_at).to_s) / 3600
      end
      { membership: membership, hours: hours, cost: hours * membership.hourly_rate }
    end
    @total_hours = @rows.sum { |row| row[:hours] }
    @total_cost = @rows.sum { |row| row[:cost] }
  rescue Date::Error
    redirect_to business_labor_summary_path(@business), alert: "Choose a valid week."
  end

  private

  def set_business
    @business = current_user.businesses.find(params[:business_id])
  end

  def require_owner
    head :forbidden unless @business.memberships.exists?(user: current_user, role: "owner")
  end

  def selected_week_start
    if params[:week_start].present?
      Date.iso8601(params[:week_start]).beginning_of_week(:monday)
    else
      @business.schedule_weeks.published.maximum(:week_start) || Date.current.beginning_of_week(:monday)
    end
  end
end
