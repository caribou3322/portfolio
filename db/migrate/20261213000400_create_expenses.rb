class CreateExpenses < ActiveRecord::Migration[7.1]
  def change
    create_table :expenses do |t|
      t.references :trip, null: false, foreign_key: true
      t.references :payer_trip_member, null: false,
                   foreign_key: { to_table: :trip_members }
      t.string :title, null: false
      t.text :mamo
      t.integer :amount, null: false
      t.boolean :exclude_drivers, null: false, default: false

      t.timestamps
    end

    add_index :expenses, [:trip_id, :created_at]
    add_check_constraint :expenses, "char_length(trim(title)) > 0",
                         name: "expenses_title_not_blank"
    add_check_constraint :expenses, "amount >= 1",
                         name: "expenses_amount_must_be_positive"
  end
end
