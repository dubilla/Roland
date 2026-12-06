class Tournament < ApplicationRecord
  has_many :groups, through: :group_tournaments
  has_many :slots
  has_many :entrants
  has_many :matchups, through: :slots
  has_many :group_tournaments
  has_many :entries, through: :group_tournaments

  validates :starts_at, presence: true

  scope :unstarted, -> { where("starts_at > ?", Time.current) }

  def locked?
    !!locked || (starts_at.present? && starts_at <= Time.current)
  end

  def delete_draw
    with_lock do
      next false if entries.exists?

      slot_ids = slots.ids
      matchup_ids = Matchup.where(slot_id: slot_ids).ids
      Opponent.where(matchup_id: matchup_ids).delete_all
      Matchup.where(id: matchup_ids).delete_all
      Slot.where(id: slot_ids).delete_all
      Entrant.where(tournament_id: id).delete_all
      true
    end
  end

  def eliminated_entrant_ids
    Opponent.joins(matchup: :slot)
      .where(slots: { tournament_id: id }, winner: [false, nil])
      .where(matchup_id: Opponent.where(winner: true).select(:matchup_id))
      .pluck(:entrant_id).to_set
  end

  def slot_depth
    slots.map(&:depth).max
  end
end
