class Opponent < ActiveRecord::Base
  belongs_to :matchup
  belongs_to :entrant

  delegate :display_name, to: :entrant
end
