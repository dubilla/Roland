require "rails_helper"

RSpec.describe Matchup, "#record_winner", type: :model do
  let(:tournament) { create :tournament, starts_at: 1.day.ago }

  before { Draw.new(tournament: tournament, entrants: "Ana\nBea\nCy\nDee\nEve\nFay\nGus\nHal").save }

  let(:entrants) { tournament.entrants.index_by(&:name) }
  let(:quarters) { tournament.slots.where(name: "Quarterfinals").order(:id).to_a }
  let(:semis) { tournament.slots.where(name: "Semifinals").order(:id).to_a }
  let(:final) { tournament.slots.find_by!(name: "Final") }

  def mark(slot, name)
    Matchup.find_by!(slot: slot).record_winner(name && entrants[name].id)
  end

  def players(slot)
    Matchup.find_by(slot: slot)&.opponents&.map { |o| o.entrant.name }
  end

  def winner(slot)
    Matchup.find_by(slot: slot)&.winner&.entrant&.name
  end

  it "marks one winner and one loser" do
    mark(quarters[0], "Bea")
    expect(Matchup.find_by!(slot: quarters[0]).opponents.map(&:winner)).to eq [false, true]
  end

  it "moves the winner into the next round, creating the match" do
    expect(Matchup.find_by(slot: semis[0])).to be_nil

    mark(quarters[1], "Dee")
    expect(players(semis[0])).to eq ["Dee"]

    mark(quarters[0], "Ana")
    expect(players(semis[0])).to eq ["Ana", "Dee"]
  end

  it "replaces a corrected winner in the next round and clears results that depended on them" do
    mark(quarters[0], "Ana")
    mark(quarters[1], "Cy")
    mark(quarters[2], "Eve")
    mark(quarters[3], "Gus")
    mark(semis[0], "Ana")
    mark(semis[1], "Gus")
    mark(final, "Ana")

    mark(quarters[0], "Bea")

    expect(players(semis[0])).to eq ["Bea", "Cy"]
    expect(winner(semis[0])).to be_nil
    expect(players(final)).to eq ["Gus"]
    expect(winner(final)).to be_nil
  end

  it "clears a later result whose opponent changed, even when its winner is still in it" do
    mark(quarters[0], "Ana")
    mark(quarters[1], "Cy")
    mark(quarters[2], "Eve")
    mark(quarters[3], "Gus")
    mark(semis[0], "Ana")
    mark(semis[1], "Gus")
    mark(final, "Gus")

    mark(quarters[0], "Bea")

    expect(players(semis[0])).to eq ["Bea", "Cy"]
    expect(winner(semis[0])).to be_nil
    expect(players(final)).to eq ["Gus"]
    expect(winner(final)).to be_nil
    expect(winner(semis[1])).to eq "Gus"
  end

  it "clears a later result when its opponent's result is cleared" do
    mark(quarters[0], "Ana")
    mark(quarters[1], "Cy")
    mark(semis[0], "Ana")

    mark(quarters[1], nil)

    expect(players(semis[0])).to eq ["Ana"]
    expect(winner(semis[0])).to be_nil
    expect(Matchup.find_by(slot: final)).to be_nil
  end

  it "refuses a result before picks lock" do
    tournament.update!(starts_at: 1.day.from_now)
    matchup = Matchup.find_by!(slot: quarters[0])
    expect(matchup.record_winner(entrants["Ana"].id)).to be false
    expect(matchup.errors[:winner_id]).to include "can't be marked until picks lock"
  end

  it "accepts a valid result after a refused one" do
    matchup = Matchup.find_by!(slot: quarters[0])
    expect(matchup.record_winner(entrants["Cy"].id)).to be false
    expect(matchup.record_winner(entrants["Ana"].id)).to be true
  end

  it "clears a result and takes the winner back out of the next round" do
    mark(quarters[0], "Ana")
    mark(quarters[0], nil)

    expect(winner(quarters[0])).to be_nil
    expect(Matchup.find_by!(slot: quarters[0]).opponents.map(&:winner)).to eq [nil, nil]
    expect(Matchup.find_by(slot: semis[0])).to be_nil
  end

  it "refuses a winner who isn't in the match" do
    matchup = Matchup.find_by!(slot: quarters[0])
    expect(matchup.record_winner(entrants["Cy"].id)).to be false
    expect(matchup.errors[:winner_id]).to be_present
    expect(winner(quarters[0])).to be_nil
  end

  it "refuses a winner until both players are known" do
    mark(quarters[0], "Ana")
    matchup = Matchup.find_by!(slot: semis[0])
    expect(matchup.record_winner(entrants["Ana"].id)).to be false
    expect(matchup.errors[:winner_id]).to include "can't be marked until both players are known"
  end
end
