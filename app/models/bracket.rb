class Bracket
  Round = Struct.new(:name, :slots)

  def initialize(tournament)
    @slots = tournament.slots.to_a
  end

  def rounds
    @rounds ||= levels.reverse.map { |slots| Round.new(Slot.round_name(slots.first.depth), slots) }
  end

  def final_slots
    levels.first || []
  end

  def children_of(slot)
    children_by_parent_id.fetch(slot.id, [])
  end

  private

  def levels
    @levels ||= begin
      result = []
      level = children_by_parent_id.fetch(nil, [])
      until level.empty?
        result << level
        level = level.flat_map { |slot| children_of(slot) }
      end
      result
    end
  end

  def children_by_parent_id
    @children_by_parent_id ||= @slots.group_by(&:parent_id).transform_values { |slots| slots.sort_by(&:id) }
  end
end
