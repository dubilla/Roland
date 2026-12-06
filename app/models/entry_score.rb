class EntryScore
  attr_reader :picks, :tournament_round_count

  def initialize(picks, tournament_round_count)
    @picks, @tournament_round_count = picks, tournament_round_count
  end

  def points
    picks.sum { |pick| pick.result == "won" ? 10 * 2**(tournament_round_count - pick.slot.depth) : 0 }
  end
end
