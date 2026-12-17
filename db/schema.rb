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

ActiveRecord::Schema[7.2].define(version: 2026_12_13_145355) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"

  create_table "activity_logs", force: :cascade do |t|
    t.bigint "trip_id", null: false
    t.bigint "actor_trip_member_id", null: false
    t.string "action_type", null: false
    t.string "target_type"
    t.bigint "target_id"
    t.string "target_title", null: false
    t.jsonb "change_details", default: {}, null: false
    t.datetime "created_at", null: false
    t.index ["actor_trip_member_id"], name: "index_activity_logs_on_actor_trip_member_id"
    t.index ["target_type", "target_id"], name: "index_activity_logs_on_target_type_and_target_id"
    t.index ["trip_id", "created_at"], name: "index_activity_logs_on_trip_id_and_created_at"
    t.index ["trip_id"], name: "index_activity_logs_on_trip_id"
    t.check_constraint "action_type::text = ANY (ARRAY['create'::character varying, 'update'::character varying, 'delete'::character varying]::text[])", name: "activity_logs_action_type_valid"
  end

  create_table "expense_drivers", force: :cascade do |t|
    t.bigint "expense_id", null: false
    t.bigint "trip_member_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["expense_id", "trip_member_id"], name: "index_expense_drivers_on_expense_and_member_unique", unique: true
    t.index ["expense_id"], name: "index_expense_drivers_on_expense_id"
    t.index ["trip_member_id"], name: "index_expense_drivers_on_trip_member_id"
  end

  create_table "expenses", force: :cascade do |t|
    t.bigint "trip_id", null: false
    t.bigint "payer_trip_member_id", null: false
    t.string "title", null: false
    t.text "mamo"
    t.integer "amount", null: false
    t.boolean "exclude_drivers", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["payer_trip_member_id"], name: "index_expenses_on_payer_trip_member_id"
    t.index ["trip_id", "created_at"], name: "index_expenses_on_trip_id_and_created_at"
    t.index ["trip_id"], name: "index_expenses_on_trip_id"
    t.check_constraint "amount >= 1", name: "expenses_amount_must_be_positive"
    t.check_constraint "char_length(TRIM(BOTH FROM title)) > 0", name: "expenses_title_not_blank"
  end

  create_table "invitations", force: :cascade do |t|
    t.bigint "team_id", null: false
    t.bigint "inviter_id", null: false
    t.string "email", null: false
    t.string "token", null: false
    t.datetime "expires_at", null: false
    t.datetime "accepted_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["inviter_id"], name: "index_invitations_on_inviter_id"
    t.index ["team_id"], name: "index_invitations_on_team_id"
    t.index ["token"], name: "index_invitations_on_token", unique: true
  end

  create_table "teams", force: :cascade do |t|
    t.string "name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "trip_members", force: :cascade do |t|
    t.bigint "trip_id", null: false
    t.bigint "user_id"
    t.string "nickname", null: false
    t.string "session_token"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "session_token_digest", limit: 64
    t.index ["session_token"], name: "index_trip_members_on_session_token"
    t.index ["session_token_digest"], name: "index_trip_members_on_session_token_digest", unique: true, where: "(session_token_digest IS NOT NULL)"
    t.index ["trip_id", "user_id"], name: "index_trip_members_on_trip_and_user_unique", unique: true, where: "(user_id IS NOT NULL)"
    t.index ["trip_id"], name: "index_trip_members_on_trip_id"
    t.index ["user_id"], name: "index_trip_members_on_user_id"
    t.check_constraint "char_length(TRIM(BOTH FROM nickname)) > 0", name: "trip_members_nickname_not_blank"
    t.check_constraint "user_id IS NOT NULL OR session_token_digest IS NOT NULL", name: "trip_members_guest_requires_token_digest"
  end

  create_table "trips", force: :cascade do |t|
    t.bigint "owner_id", null: false
    t.string "title", null: false
    t.string "invite_token", null: false
    t.date "start_date", null: false
    t.date "end_date", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["invite_token"], name: "index_trips_on_invite_token", unique: true
    t.index ["owner_id"], name: "index_trips_on_owner_id"
    t.check_constraint "char_length(TRIM(BOTH FROM title)) > 0", name: "trips_title_not_blank"
    t.check_constraint "end_date >= start_date", name: "trips_dates_are_ordered"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.string "name", default: "", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "activity_logs", "trip_members", column: "actor_trip_member_id"
  add_foreign_key "activity_logs", "trips"
  add_foreign_key "expense_drivers", "expenses"
  add_foreign_key "expense_drivers", "trip_members"
  add_foreign_key "expenses", "trip_members", column: "payer_trip_member_id"
  add_foreign_key "expenses", "trips"
  add_foreign_key "invitations", "teams"
  add_foreign_key "invitations", "users", column: "inviter_id"
  add_foreign_key "trip_members", "trips"
  add_foreign_key "trip_members", "users"
  add_foreign_key "trips", "users", column: "owner_id"
end
