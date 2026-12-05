require "rails_helper"

RSpec.describe Bracket do
  let(:tournament) { create :tournament }

  def paste_draw(size)
    Draw.new(tournament: tournament, entrants: (1..size).map { |i| "Player #{i}" }.join("\n")).save
  end

  it "names a 64-draw's six rounds from the first round to the final" do
    paste_draw(64)

    rounds = Bracket.new(tournament.reload).rounds
    expect(rounds.map(&:name)).to eq ["Round of 64", "Round of 32", "Round of 16", "Quarterfinals", "Semifinals", "Final"]
    expect(rounds.map { |round| round.slots.size }).to eq [32, 16, 8, 4, 2, 1]
  end

  it "keeps each round in draw order, so a slot's children sit next to each other in the round before" do
    paste_draw(128)

    bracket = Bracket.new(tournament.reload)
    expect(bracket.rounds.first.name).to eq "Round of 128"
    expect(bracket.rounds.first.slots.map { |slot| slot.matchup.entrants.map(&:name) }.first(2)).to eq [["Player 1", "Player 2"], ["Player 3", "Player 4"]]
    bracket.rounds.each_cons(2) do |earlier, later|
      expect(later.slots.flat_map { |slot| bracket.children_of(slot) }).to eq earlier.slots
    end
    expect(bracket.final_slots.map(&:round_name)).to eq ["Final"]
  end
end
