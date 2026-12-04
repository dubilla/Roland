class RemoveMatchupFromOpponents < ActiveRecord::Migration[4.2]
  def change
    remove_column :opponents, :matchup_id
  end
end
