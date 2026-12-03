class Tournament < ActiveRecord::Base
  has_many :groups, through: :group_tournaments
  has_many :slots
  has_many :entrants
  has_many :matchups, through: :slots

  validates :starts_at, presence: true

  scope :unstarted, -> { where("starts_at > ?", Time.current) }

  def locked?
    !!locked || (starts_at.present? && starts_at <= Time.current)
  end

  def slot_depth
    slots.map(&:depth).max
  end
end
