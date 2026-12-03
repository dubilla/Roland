class AddNameAndSeedToEntrants < ActiveRecord::Migration
  def change
    add_column :entrants, :name, :string
    add_column :entrants, :seed, :integer
    change_column_null :entrants, :player_id, true
  end
end
