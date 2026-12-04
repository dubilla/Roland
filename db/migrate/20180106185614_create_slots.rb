class CreateSlots < ActiveRecord::Migration[4.2]
  def change
    create_table :slots do |t|
      t.references :tournament
      t.timestamps
    end
  end
end
