class AddSlotToMatchup < ActiveRecord::Migration[4.2]
  def change
    add_reference :matchups, :slot, index: true, foriegn_key: true, null: false
  end
end
