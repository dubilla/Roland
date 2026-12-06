require "rails_helper"

RSpec.describe EntryScore, type: :model do
  let(:tournament) { create :tournament, starts_at: 1.day.ago }
  let(:group_tournament) { create :group_tournament, group: create(:group), tournament: tournament }
  let(:entry) { create :entry, user: create(:user), group_tournament: group_tournament }

  before { Draw.new(tournament: tournament, entrants: "Ana\nBea\nCy\nDee").save }

  let(:entrants) { tournament.entrants.index_by(&:name) }
  let(:semis) { tournament.slots.where(name: "Semifinals").order(:id) }
  let(:final) { tournament.slots.find_by!(name: "Final") }

  before do
    entry.assign_picks(semis[0].id => entrants["Ana"].id, semis[1].id => entrants["Cy"].id, final.id => entrants["Ana"].id)
  end

  def points
    Standings.new(group_tournament).row_for(entry).score.points
  end

  it "is zero before any results" do
    expect(points).to eq 0
  end

  it "scores each right pick as results come in, doubling each round" do
    semis[0].matchup.record_winner(entrants["Ana"].id)
    semis[1].matchup.record_winner(entrants["Dee"].id)
    expect(points).to eq 10

    final.reload.matchup.record_winner(entrants["Ana"].id)
    expect(points).to eq 30
  end

  def max_points
    Standings.new(group_tournament).row_for(entry).score.max_points
  end

  it "can reach every pick's points before any results" do
    expect(max_points).to eq 40
  end

  it "drops what a pick could have scored once its player is out" do
    semis[1].matchup.record_winner(entrants["Dee"].id)
    expect(max_points).to eq 30

    semis[0].matchup.record_winner(entrants["Bea"].id)
    expect(max_points).to eq 0
  end

  it "follows a corrected result" do
    semis[0].matchup.record_winner(entrants["Ana"].id)
    expect(points).to eq 10

    semis[0].matchup.record_winner(entrants["Bea"].id)
    expect(points).to eq 0
  end
end

RSpec.describe Entry, type: :model do
  it "needs a name" do
    entry = Entry.new(name: " ", user: create(:user), group_tournament: create(:group_tournament, group: create(:group), tournament: create(:tournament)))
    expect(entry).not_to be_valid
    expect(entry.errors[:name]).to be_present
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
