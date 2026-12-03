class Pick < ApplicationRecord
  belongs_to :entry
  belongs_to :slot
  belongs_to :entrant, optional: true

  delegate :name, to: :slot, prefix: true
  delegate :name, to: :entrant, prefix: true
end
