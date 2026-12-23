class RenameMamoToMemoInExpenses < ActiveRecord::Migration[7.2]
  def change
    rename_column :expenses, :mamo, :memo
  end
end