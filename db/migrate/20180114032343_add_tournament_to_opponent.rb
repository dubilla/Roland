class AddTournamentToOpponent < ActiveRecord::Migration[4.2]
  def change
    add_reference :opponents, :tournament, index: true, foreign_key: true
  end
end
