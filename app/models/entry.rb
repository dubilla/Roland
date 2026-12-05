class Entry < ApplicationRecord
  belongs_to :user
  belongs_to :group_tournament
  has_many :picks, dependent: :destroy

  delegate :tournament, to: :group_tournament
  delegate :matchups, to: :tournament

  def score
    EntryScore.new(picks, tournament.slot_depth)
  end

  def assign_picks(entrant_ids_by_slot_id)
    choices = entrant_ids_by_slot_id.to_h do |slot_id, entrant_id|
      [slot_id.to_i, entrant_id.is_a?(String) || entrant_id.is_a?(Integer) ? entrant_id.presence&.to_i : nil]
    end
    bracket = Bracket.new(Tournament.includes(slots: { matchup: { opponents: :entrant } }).find(tournament.id))
    winners = {}
    bracket.slots_bottom_up.each do |slot|
      winners[slot.id] = bracket.contenders(slot, winners).compact.detect { |entrant| entrant.id == choices[slot.id] }
    end

    picks_by_slot_id = picks.index_by(&:slot_id)
    transaction do
      bracket.slots_bottom_up.each do |slot|
        pick = picks_by_slot_id[slot.id] || picks.build(slot: slot)
        pick.entrant = winners[slot.id]
        pick.save! if pick.new_record? || pick.changed?
      end
    end
  end
end
