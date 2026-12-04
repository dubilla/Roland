class CreateJoinTableGroupTournament < ActiveRecord::Migration[4.2]
  def change
    create_join_table :groups, :tournaments do |t|
       t.index [:group_id, :tournament_id]
       t.index [:tournament_id, :group_id]
    end
  end
end
