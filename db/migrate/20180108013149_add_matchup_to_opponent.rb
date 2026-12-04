class AddMatchupToOpponent < ActiveRecord::Migration[4.2]
  def change
    add_reference :opponents, :matchup, index: true, foreign_key: true, null: false
  end
end
