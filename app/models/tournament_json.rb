module TournamentJson
  def self.summary(tournament)
    {
      id: tournament.id,
      name: tournament.name,
      starts_at: tournament.starts_at&.iso8601,
      locked: tournament.locked?,
      locked_by_hand: !!tournament.locked,
      draw_size: tournament.entrants.size,
      seeded: tournament.entrants.count { |e| e.seed.present? }
    }
  end

  def self.detail(tournament)
    tournament = Tournament.includes(:entrants, slots: { matchup: { opponents: :entrant } }).find(tournament.id)
    summary(tournament).merge(
      rounds: Bracket.new(tournament).rounds.map do |round|
        {
          name: round.name,
          matchups: round.slots.filter_map(&:matchup).map { |matchup| matchup_detail(matchup) }
        }
      end
    )
  end

  def self.matchup_detail(matchup)
    {
      id: matchup.id,
      opponents: matchup.opponents.sort_by(&:id).map do |o|
        { entrant_id: o.entrant_id, name: o.entrant.display_name, winner: !!o.winner }
      end
    }
  end

  def self.result(matchup)
    matchup = Matchup.includes(:slot, opponents: :entrant).find(matchup.id)
    { round: matchup.slot.round_name }.merge(matchup_detail(matchup))
  end
end
