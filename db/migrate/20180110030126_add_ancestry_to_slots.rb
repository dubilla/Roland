class AddAncestryToSlots < ActiveRecord::Migration[4.2]
  def change
    add_column :slots, :ancestry, :string
    add_index :slots, :ancestry
  end
end
