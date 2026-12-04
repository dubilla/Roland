class CreateOpponents < ActiveRecord::Migration[4.2]
  def change
    create_table :opponents do |t|
      t.string :name
      t.references :tournament, index: true, foreign_key: true, null: false
    end
  end
end
