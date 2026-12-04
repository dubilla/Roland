class CreatePicks < ActiveRecord::Migration[4.2]
  def change
    create_table :picks do |t|
      t.references :entry
      t.timestamps
    end
  end
end
