class AddSlotToPick < ActiveRecord::Migration[4.2]
  def change
    add_reference :picks, :slot, index: true, foreign_key: true
  end
end
