class Entrant < ApplicationRecord
  belongs_to :tournament
  belongs_to :player, optional: true
  has_many :picks
  has_many :opponents, inverse_of: :opponent
  has_many :matchups, through: :opponents

  delegate :name, to: :tournament, prefix: true

  validate :name_or_player_present

  def name
    self[:name].presence || player&.name
  end

  def display_name
    seed ? "(#{seed}) #{name}" : name
  end

  private

  def name_or_player_present
    errors.add(:name, "can't be blank") if self[:name].blank? && player.nil?
  end
end
