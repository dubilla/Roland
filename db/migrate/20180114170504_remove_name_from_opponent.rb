class RemoveNameFromOpponent < ActiveRecord::Migration[4.2]
  def change
    remove_column :opponents, :name
  end
end
