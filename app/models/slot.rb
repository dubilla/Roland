class Slot < ApplicationRecord
  belongs_to :tournament
  has_ancestry
  has_one :matchup
  has_many :picks

  def self.round_name(depth)
    case depth
    when 0 then "Final"
    when 1 then "Semifinals"
    when 2 then "Quarterfinals"
    else "Round of #{2**(depth + 1)}"
    end
  end

  def round_name
    self.class.round_name(depth)
  end
end
