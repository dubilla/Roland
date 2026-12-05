class Matchup < ApplicationRecord
  belongs_to :slot
  has_many :opponents, -> { order(:id) }, inverse_of: :matchup
  has_many :entrants, through: :opponents

  accepts_nested_attributes_for :opponents

  delegate :name, to: :slot, prefix: true
  delegate :tournament, to: :slot

  def winner
    opponents.detect(&:winner)
  end
end
