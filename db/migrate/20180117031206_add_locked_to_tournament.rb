class AddLockedToTournament < ActiveRecord::Migration[4.2]
  def change
    add_column :tournaments, :locked, :boolean
  end
end
