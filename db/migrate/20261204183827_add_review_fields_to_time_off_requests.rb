class AddReviewFieldsToTimeOffRequests < ActiveRecord::Migration[8.1]
  def change
    add_column :time_off_requests, :status, :string, default: "pending", null: false
    add_column :time_off_requests, :reviewed_by_id, :integer
    add_column :time_off_requests, :reviewed_at, :datetime

    add_index :time_off_requests, :status
    add_index :time_off_requests, :reviewed_by_id
    add_foreign_key :time_off_requests, :memberships, column: :reviewed_by_id
  end
end
