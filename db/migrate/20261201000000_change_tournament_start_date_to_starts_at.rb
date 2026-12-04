class ChangeTournamentStartDateToStartsAt < ActiveRecord::Migration[4.2]
  def up
    execute <<-SQL
      ALTER TABLE tournaments
        ALTER COLUMN start_date TYPE timestamp
        USING (start_date::timestamp AT TIME ZONE 'America/New_York' AT TIME ZONE 'UTC')
    SQL
    rename_column :tournaments, :start_date, :starts_at
  end

  def down
    rename_column :tournaments, :starts_at, :start_date
    execute <<-SQL
      ALTER TABLE tournaments
        ALTER COLUMN start_date TYPE date
        USING ((start_date AT TIME ZONE 'UTC' AT TIME ZONE 'America/New_York')::date)
    SQL
  end
end
