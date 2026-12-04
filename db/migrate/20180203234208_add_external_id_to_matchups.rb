class AddExternalIdToMatchups < ActiveRecord::Migration[4.2]
  def change
    add_column :matchups, :external_id, :integer
  end
end
