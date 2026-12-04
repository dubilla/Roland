class RemoveOpponentFromTournament < ActiveRecord::Migration[4.2]
  def change
    remove_reference :opponents, :tournament, index: true, foreign_key: true
  end
end
