class AddNameAndSeedToEntrants < ActiveRecord::Migration[4.2]
  def change
    add_column :entrants, :name, :string
    add_column :entrants, :seed, :integer
    change_column_null :entrants, :player_id, true
  end
end
