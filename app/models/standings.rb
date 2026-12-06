class Standings
  Row = Struct.new(:rank, :entry, :score, :tied) do
    def rank_label
      tied ? "T#{rank}" : rank.to_s
    end

    def place
      "#{"Tied " if tied}#{rank.ordinalize}"
    end
  end

  def initialize(group_tournament)
    @group_tournament = group_tournament
  end

  def rows
    @rows ||= begin
      tournament = @group_tournament.tournament
      round_count = tournament.slot_depth
      eliminated = tournament.eliminated_entrant_ids
      entries = @group_tournament.entries.includes(:user, picks: { slot: { matchup: :opponents } })
      scored = entries.map { |entry| Row.new(nil, entry, EntryScore.new(entry.picks, round_count, eliminated)) }
      scored.sort_by! { |row| [-row.score.points, -row.score.max_points, row.entry.name.to_s.downcase] }
      scored.each_with_index do |row, index|
        previous = scored[index - 1] if index.positive?
        row.rank = previous && previous.score.points == row.score.points ? previous.rank : index + 1
      end
      scored.group_by(&:rank).each_value { |rows| rows.each { |row| row.tied = rows.size > 1 } }
      scored
    end
  end

  def row_for(entry)
    rows.find { |row| row.entry.id == entry.id }
  end
end
