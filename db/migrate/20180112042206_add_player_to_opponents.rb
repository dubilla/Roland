class AddPlayerToOpponents < ActiveRecord::Migration[4.2]
  def change
    add_reference :opponents, :player, index: true, foreign_key: true, null: false
  end
end
