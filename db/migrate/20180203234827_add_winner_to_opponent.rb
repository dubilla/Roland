class AddWinnerToOpponent < ActiveRecord::Migration[4.2]
  def change
    add_column :opponents, :winner, :boolean
  end
end
