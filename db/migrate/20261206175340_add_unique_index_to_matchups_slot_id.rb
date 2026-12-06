class AddUniqueIndexToMatchupsSlotId < ActiveRecord::Migration[8.1]
  def change
    remove_index :matchups, :slot_id
    add_index :matchups, :slot_id, unique: true
  end
end
