class EntryScore
  attr_reader :picks, :tournament_round_count, :eliminated_entrant_ids

  def initialize(picks, tournament_round_count, eliminated_entrant_ids)
    @picks, @tournament_round_count, @eliminated_entrant_ids = picks, tournament_round_count, eliminated_entrant_ids
  end

  def points
    picks.sum { |pick| pick.result == "won" ? value(pick) : 0 }
  end

  def max_points
    picks.sum do |pick|
      case pick.result
      when "won" then value(pick)
      when nil then pick.entrant_id && !eliminated_entrant_ids.include?(pick.entrant_id) ? value(pick) : 0
      else 0
      end
    end
  end

  private

  def value(pick)
    10 * 2**(tournament_round_count - pick.slot.depth)
  end
end
