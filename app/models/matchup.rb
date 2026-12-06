class Matchup < ApplicationRecord
  belongs_to :slot
  has_many :opponents, -> { order(:id) }, inverse_of: :matchup, dependent: :delete_all
  has_many :entrants, through: :opponents

  delegate :name, to: :slot, prefix: true
  delegate :tournament, to: :slot

  attr_writer :winner_id

  def winner
    opponents.detect(&:winner)
  end

  def winner_id
    @winner_id || winner&.entrant_id
  end

  def ready?
    opponents.size == 2
  end

  def record_winner(entrant_id)
    entrant_id = entrant_id.presence&.to_i
    self.winner_id = entrant_id
    errors.clear
    tournament.with_lock do
      opponents.reload
      if !tournament.locked?
        errors.add(:winner_id, "can't be marked until picks lock")
      elsif entrant_id && !ready?
        errors.add(:winner_id, "can't be marked until both players are known")
      elsif entrant_id && opponents.none? { |o| o.entrant_id == entrant_id }
        errors.add(:winner_id, "has to be one of the two players")
      else
        opponents.each { |o| o.update!(winner: entrant_id && o.entrant_id == entrant_id) }
        advance_from(slot)
      end
    end
    errors.empty?
  end

  private

  def advance_from(child)
    parent = child.parent
    return unless parent

    advancing = parent.children.order(:id).map { |c| c.matchup&.winner&.entrant_id }.compact
    matchup = parent.matchup
    return if matchup.nil? && advancing.empty?

    matchup ||= Matchup.create!(slot: parent, tournament_id: tournament.id)
    return if matchup.opponents.map(&:entrant_id) == advancing

    decided = matchup.winner.present?
    if advancing.empty?
      matchup.destroy!
    else
      matchup.opponents.delete_all
      advancing.each { |id| matchup.opponents.create!(entrant_id: id) }
    end
    advance_from(parent) if decided
  end
end
