class AddLockVersionToTimeOffRequests < ActiveRecord::Migration[8.1]
  def change
    add_column :time_off_requests, :lock_version, :integer, default: 0, null: false
  end
end
