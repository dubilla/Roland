require "rails_helper"

RSpec.describe Draw do
  let(:tournament) { create :tournament }
  let(:eight) do
    <<~DRAW
      1 Jannik Sinner
      Qualifier

      Learner Tien
      8 Holger Rune
      5 Jack Draper
      Joao Fonseca
      Bye
      2 Carlos Alcaraz
    DRAW
  end

  it "builds entrants, the slot tree and first-round matchups from the pasted lines" do
    expect(Draw.new(tournament: tournament, entrants: eight).save).to be true

    expect(tournament.entrants.map(&:display_name)).to eq [
      "(1) Jannik Sinner", "Qualifier", "Learner Tien", "(8) Holger Rune",
      "(5) Jack Draper", "Joao Fonseca", "Bye", "(2) Carlos Alcaraz"
    ]

    slots = tournament.slots.order(:id)
    expect(slots.count).to eq 7
    expect(slots.map(&:depth)).to eq [2, 2, 2, 2, 1, 1, 0]
    expect(slots.map(&:name)).to eq ["Quarterfinals"] * 4 + ["Semifinals"] * 2 + ["Final"]
    expect(slots[0].parent).to eq slots[4]
    expect(slots[1].parent).to eq slots[4]
    expect(slots[2].parent).to eq slots[5]
    expect(slots[3].parent).to eq slots[5]
    expect(slots[4].parent).to eq slots[6]
    expect(slots[5].parent).to eq slots[6]

    matchups = tournament.matchups.order(:id)
    expect(matchups.map { |m| m.opponents.order(:id).map(&:display_name) }).to eq [
      ["(1) Jannik Sinner", "Qualifier"],
      ["Learner Tien", "(8) Holger Rune"],
      ["(5) Jack Draper", "Joao Fonseca"],
      ["Bye", "(2) Carlos Alcaraz"]
    ]
  end

  it "names early rounds by how many players are left" do
    Draw.new(tournament: tournament, entrants: (1..32).map { |i| "Player #{i}" }.join("\n")).save
    expect(tournament.slots.order(:id).map(&:name).uniq).to eq ["Round of 32", "Round of 16", "Quarterfinals", "Semifinals", "Final"]
    expect(tournament.slots.count).to eq 31
  end

  it "rejects a draw that isn't a supported size" do
    draw = Draw.new(tournament: tournament, entrants: "A\nB\nC")
    expect(draw.save).to be false
    expect(draw.errors.full_messages).to eq ["A draw needs 2, 4, 8, 16, 32, 64 or 128 entrants, one per line. This one has 3."]
    expect(tournament.entrants).to be_empty
  end

  it "rejects a second draw for the same tournament" do
    Draw.new(tournament: tournament, entrants: "A\nB").save
    draw = Draw.new(tournament: tournament, entrants: "C\nD")
    expect(draw.save).to be false
    expect(draw.errors.full_messages).to eq ["The French Open already has a draw."]
    expect(tournament.entrants.count).to eq 2
  end

  it "reads seeds in the usual formats and treats non-breaking spaces as spaces" do
    pasted = ["1\u00a0Jannik Sinner", "(2) Carlos Alcaraz", "[3] Alexander Zverev", "4. Taylor Fritz",
              "Jack Draper (5)", "Holger Rune [8]", "\u00a0", "76ers Fan", "999999 Big Number"].join("\n")
    draw = Draw.new(tournament: tournament, entrants: pasted)
    expect(draw.lines).to eq [
      [1, "Jannik Sinner"], [2, "Carlos Alcaraz"], [3, "Alexander Zverev"], [4, "Taylor Fritz"],
      [5, "Jack Draper"], [8, "Holger Rune"], [nil, "76ers Fan"], [nil, "999999 Big Number"]
    ]
  end

  it "gives entries made before the draw a pick for every slot" do
    group_tournament = create :group_tournament, group: create(:group), tournament: tournament
    entry = create :entry, user: create(:user), group_tournament: group_tournament
    Draw.new(tournament: tournament, entrants: "A\nB\nC\nD").save
    expect(entry.picks.map(&:slot)).to match_array tournament.slots
  end
end

RSpec.describe Entrant do
  it "needs a name or a player" do
    tournament = create(:tournament)
    expect(Entrant.new(tournament: tournament)).not_to be_valid
    expect(Entrant.new(tournament: tournament, name: "Qualifier")).to be_valid
  end
end
