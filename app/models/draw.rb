class Draw
  include ActiveModel::Model

  SIZES = [2, 4, 8, 16, 32, 64, 128].freeze
  LEADING_SEED = /\A[(\[]?(\d{1,3})[)\].]?\s+(.+)\z/
  TRAILING_SEED = /\A(.+?)\s+[(\[](\d{1,3})[)\]]\z/

  attr_accessor :tournament, :entrants

  validate :size_is_supported
  validate :tournament_has_no_draw

  def save
    tournament.with_lock do
      return false unless valid?

      created = lines.map { |seed, name| tournament.entrants.create!(name: name, seed: seed) }
      rounds = build_rounds
      rounds.first.each_with_index do |slot, i|
        matchup = Matchup.create!(slot: slot, tournament_id: tournament.id)
        created[2 * i, 2].each { |entrant| matchup.opponents.create!(entrant: entrant) }
      end
      build_picks_for_existing_entries(rounds.flatten)
    end
    true
  end

  def lines
    @lines ||= entrants.to_s.lines.map { |line| line.gsub(/[[:space:]]+/, " ").strip }.reject(&:empty?).map do |line|
      if (match = LEADING_SEED.match(line))
        [match[1].to_i, match[2]]
      elsif (match = TRAILING_SEED.match(line))
        [match[2].to_i, match[1]]
      else
        [nil, line]
      end
    end
  end

  private

  def build_rounds
    rounds = []
    size = lines.size / 2
    while size >= 1
      rounds << Array.new(size) { tournament.slots.create!(name: round_name(size * 2)) }
      size /= 2
    end
    rounds.reverse.each_cons(2) do |parents, children|
      children.each_with_index { |child, i| child.update!(parent: parents[i / 2]) }
    end
    rounds
  end

  def build_picks_for_existing_entries(slots)
    Entry.joins(:group_tournament).where(group_tournaments: { tournament_id: tournament.id }).each do |entry|
      slots.each { |slot| entry.picks.create!(slot: slot) }
    end
  end

  def round_name(players)
    case players
    when 2 then "Final"
    when 4 then "Semifinals"
    when 8 then "Quarterfinals"
    else "Round of #{players}"
    end
  end

  def size_is_supported
    unless SIZES.include?(lines.size)
      errors.add(:base, "A draw needs 2, 4, 8, 16, 32, 64 or 128 entrants, one per line. This one has #{lines.size}.")
    end
  end

  def tournament_has_no_draw
    errors.add(:base, "#{tournament.name} already has a draw.") if tournament.slots.exists?
  end
end
