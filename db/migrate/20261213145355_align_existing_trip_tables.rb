
class AlignExistingTripTables < ActiveRecord::Migration[7.1]
  def change
    # tripsテーブルの調整
    change_column_null :trips, :start_date, false
    change_column_null :trips, :end_date, false

    add_check_constraint :trips, "char_length(trim(title)) > 0",
                         name: "trips_title_not_blank"
    add_check_constraint :trips, "end_date >= start_date",
                         name: "trips_dates_are_ordered"

    # trip_membersテーブルの調整
    add_column :trip_members, :session_token_digest, :string, limit: 64

    add_index :trip_members, [:trip_id, :user_id],
              unique: true,
              where: "user_id IS NOT NULL",
              name: "index_trip_members_on_trip_and_user_unique"

    add_index :trip_members, :session_token_digest,
              unique: true,
              where: "session_token_digest IS NOT NULL"

    add_check_constraint :trip_members,
                         "char_length(trim(nickname)) > 0",
                         name: "trip_members_nickname_not_blank"

    add_check_constraint :trip_members,
                         "user_id IS NOT NULL OR session_token_digest IS NOT NULL",
                         name: "trip_members_guest_requires_token_digest"
  end
end
