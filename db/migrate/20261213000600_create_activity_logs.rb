class CreateActivityLogs < ActiveRecord::Migration[7.1]
  def change
    create_table :activity_logs do |t|
      t.references :trip, null: false, foreign_key: true
      t.references :actor_trip_member, null: false,
                   foreign_key: { to_table: :trip_members }

      t.string :action_type, null: false
      t.string :target_type
      t.bigint :target_id
      t.string :target_title, null: false
      t.jsonb :change_details, null: false, default: {}

      # 操作ログは追記専用にするためupdated_atは持たせない。
      t.datetime :created_at, null: false
    end

    add_index :activity_logs, [:trip_id, :created_at]
    add_index :activity_logs, [:target_type, :target_id]
    add_check_constraint :activity_logs,
                         "action_type IN ('create', 'update', 'delete')",
                         name: "activity_logs_action_type_valid"
  end
end
