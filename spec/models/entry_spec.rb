require "rails_helper"

RSpec.describe Entry, type: :model do
  describe '#score' do
    let(:user) { create :user }
    let(:group) { create :group }
    let(:tournament) { create :tournament }
    let(:group_tournament) { create :group_tournament, group: group, tournament: tournament }
    let!(:entry) { create :entry, user: user, group_tournament: group_tournament }
    context 'there is one depth' do
      let!(:first_round_slot1) { create :slot, tournament: tournament }
      let!(:first_round_slot2) { create :slot, tournament: tournament }
      let!(:first_round_winner_pick) { create :pick, winner: true, entry: entry, slot: first_round_slot1 }
      let!(:first_round_loser_pick) { create :pick, winner: false, entry: entry, slot: first_round_slot2 }
      it 'sums up correctly' do
        expect(entry.score.points).to eq 10
      end
    end
    context 'there is three levels of depth' do
      let(:first_round_slot) { create :slot, tournament: tournament, parent: second_round_slot1 }
      let(:second_round_slot1) { create :slot, tournament: tournament, parent: third_round_slot1 }
      let(:second_round_slot2) { create :slot, tournament: tournament, parent: third_round_slot2 }
      let(:third_round_slot1) { create :slot, tournament: tournament }
      let(:third_round_slot2) { create :slot, tournament: tournament }
      let!(:first_round_winner_pick) { create :pick, winner: true, entry: entry, slot: first_round_slot }
      let!(:second_round_winner_pick) { create :pick, winner: true, entry: entry, slot: second_round_slot1 }
      let!(:second_round_loser_pick) { create :pick, winner: false, entry: entry, slot: second_round_slot2 }
      let!(:third_round_winner_pick1) { create :pick, winner: true, entry: entry, slot: third_round_slot1 }
      let!(:third_round_winner_pick2) { create :pick, winner: true, entry: entry, slot: third_round_slot2 }
      it 'sums up correctly' do
        expect(entry.score.points).to eq 110
      end
    end
  end
end

RSpec.describe Entry, "#assign_picks", type: :model do
  let(:tournament) { create :tournament }
  let(:group_tournament) { create :group_tournament, group: create(:group), tournament: tournament }
  let(:entry) { create :entry, user: create(:user), group_tournament: group_tournament }

  before { Draw.new(tournament: tournament, entrants: "Ana\nBea\nCy\nDee").save }

  let(:entrants) { tournament.entrants.order(:id).index_by(&:name) }
  let(:semis) { tournament.slots.where(name: "Semifinals").order(:id) }
  let(:final) { tournament.slots.find_by!(name: "Final") }

  def picked
    entry.picks.reload.includes(:entrant).sort_by(&:slot_id).map { |pick| pick.entrant&.name }
  end

  it "saves a consistent bracket" do
    entry.assign_picks(semis[0].id.to_s => entrants["Bea"].id.to_s, semis[1].id.to_s => entrants["Cy"].id.to_s, final.id.to_s => entrants["Cy"].id.to_s)
    expect(picked).to eq ["Bea", "Cy", "Cy"]
  end

  it "keeps a partial bracket and treats blanks as no pick" do
    entry.assign_picks(semis[0].id => entrants["Ana"].id, semis[1].id => "")
    expect(picked).to eq ["Ana", nil, nil]
  end

  it "drops picks that aren't one of the two contenders" do
    entry.assign_picks(semis[0].id => entrants["Cy"].id, semis[1].id => entrants["Dee"].id, final.id => entrants["Ana"].id)
    expect(picked).to eq [nil, "Dee", nil]
  end

  it "creates picks missing for any slot" do
    entry.assign_picks(final.id => nil, semis[0].id => entrants["Ana"].id)
    expect(entry.picks.count).to eq 3
  end
end
