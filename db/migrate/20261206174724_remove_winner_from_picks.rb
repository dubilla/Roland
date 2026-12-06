class RemoveWinnerFromPicks < ActiveRecord::Migration[8.1]
  def change
    remove_column :picks, :winner, :boolean
  end
end
