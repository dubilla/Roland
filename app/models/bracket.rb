class Bracket
  Round = Struct.new(:name, :slots)

  def initialize(tournament)
    @slots = tournament.slots.to_a
  end

  def rounds
    @rounds ||= levels.reverse.map { |slots| Round.new(Slot.round_name(slots.first.depth), slots) }
  end

  def slots_bottom_up
    rounds.flat_map(&:slots)
  end

  def final_slots
    levels.first || []
  end

  def children_of(slot)
    children_by_parent_id.fetch(slot.id, [])
  end

  def position_of(slot)
    slot.parent_id ? children_of_parent(slot).index(slot) : nil
  end

  def contenders(slot, winners_by_slot_id)
    children = children_of(slot)
    if children.empty?
      slot.matchup ? slot.matchup.opponents.map(&:entrant) : []
    else
      children.map { |child| winners_by_slot_id[child.id] }
    end
  end

  private

  def children_of_parent(slot)
    children_by_parent_id.fetch(slot.parent_id, [])
  end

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
