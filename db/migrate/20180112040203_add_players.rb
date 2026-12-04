class AddPlayers < ActiveRecord::Migration[4.2]
  def change
    create_table :players do |t|
      t.string :first_name
      t.string :last_name
      t.integer :external_id, null: false

      t.timestamps
    end
  end
end
