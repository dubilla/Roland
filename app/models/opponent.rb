class Opponent < ApplicationRecord
  belongs_to :matchup
  belongs_to :entrant

  delegate :display_name, to: :entrant
end
