class AddOpponentToPick < ActiveRecord::Migration[4.2]
  def change
    add_reference :picks, :opponent, index: true, foreign_key: true
  end
end
