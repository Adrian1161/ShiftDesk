class AddHourlyRateToMemberships < ActiveRecord::Migration[8.1]
  def change
    add_column :memberships, :hourly_rate, :decimal, precision: 10, scale: 2, default: 0, null: false
  end
end
