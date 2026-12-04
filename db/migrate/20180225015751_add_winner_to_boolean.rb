class AddWinnerToBoolean < ActiveRecord::Migration[4.2]
  def change
    add_column :picks, :winner, :boolean
  end
end
