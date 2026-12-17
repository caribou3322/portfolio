class CreateExpenseDrivers < ActiveRecord::Migration[7.1]
  def change
    create_table :expense_drivers do |t|
      t.references :expense, null: false, foreign_key: true
      t.references :trip_member, null: false,
                   foreign_key: { to_table: :trip_members }

      t.timestamps
    end

    add_index :expense_drivers, [:expense_id, :trip_member_id],
              unique: true,
              name: "index_expense_drivers_on_expense_and_member_unique"
  end
end
