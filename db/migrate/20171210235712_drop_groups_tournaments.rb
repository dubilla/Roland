class DropGroupsTournaments < ActiveRecord::Migration[4.2]
  def change
    drop_table :groups_tournaments
  end
end
