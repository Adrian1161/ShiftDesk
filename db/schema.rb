# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_12_06_211132) do
  create_table "availabilities", force: :cascade do |t|
    t.integer "membership_id", null: false
    t.integer "day_of_week", null: false
    t.time "start_time", null: false
    t.time "end_time", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["membership_id", "day_of_week", "start_time", "end_time"], name: "index_availabilities_on_membership_and_window", unique: true
    t.index ["membership_id"], name: "index_availabilities_on_membership_id"
  end

  create_table "businesses", force: :cascade do |t|
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "employees", force: :cascade do |t|
    t.string "name"
    t.integer "business_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["business_id"], name: "index_employees_on_business_id"
  end

  create_table "invitations", force: :cascade do |t|
    t.integer "business_id", null: false
    t.integer "invited_by_id", null: false
    t.string "email", null: false
    t.datetime "accepted_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["business_id"], name: "index_invitations_on_business_id"
    t.index ["invited_by_id"], name: "index_invitations_on_invited_by_id"
  end

  create_table "memberships", force: :cascade do |t|
    t.integer "user_id", null: false
    t.integer "business_id", null: false
    t.string "role", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.decimal "hourly_rate", precision: 10, scale: 2, default: "0.0", null: false
    t.index ["business_id"], name: "index_memberships_on_business_id"
    t.index ["user_id", "business_id"], name: "index_memberships_on_user_id_and_business_id", unique: true
    t.index ["user_id"], name: "index_memberships_on_user_id"
  end

  create_table "schedule_weeks", force: :cascade do |t|
    t.integer "business_id", null: false
    t.date "week_start", null: false
    t.string "status", default: "draft", null: false
    t.datetime "published_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["business_id", "week_start"], name: "index_schedule_weeks_on_business_id_and_week_start", unique: true
    t.index ["business_id"], name: "index_schedule_weeks_on_business_id"
  end

  create_table "shifts", force: :cascade do |t|
    t.integer "schedule_week_id", null: false
    t.integer "membership_id"
    t.datetime "starts_at", null: false
    t.datetime "ends_at", null: false
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["membership_id"], name: "index_shifts_on_membership_id"
    t.index ["schedule_week_id"], name: "index_shifts_on_schedule_week_id"
  end

  create_table "swap_requests", force: :cascade do |t|
    t.integer "shift_id", null: false
    t.integer "requester_id", null: false
    t.integer "taker_id"
    t.string "status", default: "offered", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["requester_id"], name: "index_swap_requests_on_requester_id"
    t.index ["shift_id"], name: "index_swap_requests_on_shift_id"
    t.index ["shift_id"], name: "index_swap_requests_on_shift_id_when_unresolved", unique: true, where: "status IN ('offered', 'accepted')"
    t.index ["taker_id"], name: "index_swap_requests_on_taker_id"
  end

  create_table "time_off_requests", force: :cascade do |t|
    t.integer "membership_id", null: false
    t.date "start_date", null: false
    t.date "end_date", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "status", default: "pending", null: false
    t.integer "reviewed_by_id"
    t.datetime "reviewed_at"
    t.integer "lock_version", default: 0, null: false
    t.index ["membership_id"], name: "index_time_off_requests_on_membership_id"
    t.index ["reviewed_by_id"], name: "index_time_off_requests_on_reviewed_by_id"
    t.index ["status"], name: "index_time_off_requests_on_status"
  end

  create_table "users", force: :cascade do |t|
    t.string "name", null: false
    t.string "email", null: false
    t.string "password_digest", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
  end

  add_foreign_key "availabilities", "memberships"
  add_foreign_key "employees", "businesses"
  add_foreign_key "invitations", "businesses"
  add_foreign_key "invitations", "users", column: "invited_by_id"
  add_foreign_key "memberships", "businesses"
  add_foreign_key "memberships", "users"
  add_foreign_key "schedule_weeks", "businesses"
  add_foreign_key "shifts", "memberships"
  add_foreign_key "shifts", "schedule_weeks"
  add_foreign_key "swap_requests", "memberships", column: "requester_id"
  add_foreign_key "swap_requests", "memberships", column: "taker_id"
  add_foreign_key "swap_requests", "shifts"
  add_foreign_key "time_off_requests", "memberships"
  add_foreign_key "time_off_requests", "memberships", column: "reviewed_by_id"
end
