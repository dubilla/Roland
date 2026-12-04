class AddNameToSlot < ActiveRecord::Migration[4.2]
  def change
    add_column :slots, :name, :string
  end
end
