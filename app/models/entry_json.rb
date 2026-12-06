module EntryJson
  def self.summary(entry, total = entry.tournament.slots.size)
    made = entry.picks.count { |pick| pick.entrant_id }
    {
      id: entry.id,
      name: entry.name,
      owner: entry.user.email,
      pool: entry.group_tournament.group.name,
      tournament_id: entry.group_tournament.tournament_id,
      picks_made: made,
      picks_total: total,
      complete: made == total
    }
  end

  def self.detail(entry)
    entry = Entry.includes(:user, group_tournament: :group, picks: :entrant).find(entry.id)
    tournament = Tournament.includes(slots: { matchup: { opponents: :entrant } }).find(entry.group_tournament.tournament_id)
    bracket = Bracket.new(tournament)
    picks_by_slot_id = entry.picks.index_by(&:slot_id)
    summary(entry, bracket.slots_bottom_up.size).merge(
      rounds: bracket.rounds.map do |round|
        {
          name: round.name,
          picks: round.slots.map do |slot|
            { slot_id: slot.id, winner: picks_by_slot_id[slot.id]&.entrant&.display_name }
          end
        }
      end
    )
  end
end
