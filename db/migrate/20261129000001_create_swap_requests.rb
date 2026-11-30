class CreateSwapRequests < ActiveRecord::Migration[8.1]
  def change
    create_table :swap_requests do |t|
      t.references :shift, null: false, foreign_key: true
      # The employee giving the shift away, and the coworker who accepts it.
      t.references :requester, null: false, foreign_key: { to_table: :memberships }
      t.references :taker, foreign_key: { to_table: :memberships }
      t.string :status, null: false, default: "offered"

      t.timestamps
    end
    # A shift can only have one swap in progress at a time.
    add_index :swap_requests, :shift_id, unique: true, where: "status IN ('offered', 'accepted')",
              name: "index_swap_requests_on_shift_id_when_unresolved"
  end
end
