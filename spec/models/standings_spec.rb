require "rails_helper"

RSpec.describe Standings, type: :model do
  let(:tournament) { create :tournament, starts_at: 1.day.ago }
  let(:group_tournament) { create :group_tournament, group: create(:group), tournament: tournament }

  before { Draw.new(tournament: tournament, entrants: "Ana\nBea\nCy\nDee").save }

  let(:entrants) { tournament.entrants.index_by(&:name) }
  let(:semis) { tournament.slots.where(name: "Semifinals").order(:id) }
  let(:final) { tournament.slots.find_by!(name: "Final") }

  def entry_picking(name, semi_winners, champion)
    user = create :user, email: "#{name.downcase}@example.com"
    create(:entry, name: name, user: user, group_tournament: group_tournament).tap do |entry|
      entry.assign_picks(semis[0].id => entrants[semi_winners[0]].id, semis[1].id => entrants[semi_winners[1]].id, final.id => entrants[champion].id)
    end
  end

  it "ranks by points, breaks ties on max and shares the rank on equal points" do
    entry_picking("Ann", %w[Ana Cy], "Ana")
    entry_picking("Bo", %w[Ana Dee], "Dee")
    entry_picking("Cal", %w[Bea Dee], "Bea")
    entry_picking("Di", %w[Bea Cy], "Cy")

    semis[0].matchup.record_winner(entrants["Ana"].id)
    semis[1].matchup.record_winner(entrants["Dee"].id)

    rows = Standings.new(group_tournament).rows
    expect(rows.map { |row| [row.rank_label, row.place, row.entry.name, row.score.points, row.score.max_points] }).to eq [
      ["1", "1st", "Bo", 20, 40],
      ["T2", "Tied 2nd", "Ann", 10, 30],
      ["T2", "Tied 2nd", "Cal", 10, 10],
      ["4", "4th", "Di", 0, 0]
    ]
  end
end
