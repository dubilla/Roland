require "rails_helper"

RSpec.feature "Picks", type: :feature do
  let(:user) { create :user }
  let(:tournament) { create :tournament, name: "Small Open" }
  let(:group_tournament) { create :group_tournament, group: create(:group), tournament: tournament }
  let!(:entry) { create :entry, name: "My First", user: user, group_tournament: group_tournament }

  before do
    Draw.new(tournament: tournament, entrants: ["1 Clemson", "Alabama", "Georgia", "Oklahoma", "Ohio State", "USC", "Auburn", "2 UCF"].join("\n")).save
    login_as(user, scope: :user)
  end

  def matchup(round, index)
    page.all(".round[data-round='#{round}'] section")[index]
  end

  def pick(round, index, name)
    within(matchup(round, index)) { choose name }
  end

  def slot(name, index = 0)
    tournament.slots.where(name: name).order(:id)[index]
  end

  scenario "filling out a whole bracket" do
    visit group_tournament_entry_path(group_tournament, entry)
    expect(page).to have_text "0 of 7 picks made"
    within(matchup("Semifinals", 0)) do
      expect(page).to have_field type: "radio", disabled: true, count: 2
    end

    pick "Quarterfinals", 0, "(1) Clemson"
    pick "Quarterfinals", 1, "Georgia"
    pick "Quarterfinals", 2, "USC"
    pick "Quarterfinals", 3, "(2) UCF"
    click_button "Save picks"
    expect(page).to have_text "Picks saved"
    expect(page).to have_text "4 of 7 picks made"
    within(matchup("Quarterfinals", 0)) { expect(page).to have_checked_field "(1) Clemson" }

    pick "Semifinals", 0, "Georgia"
    pick "Semifinals", 1, "(2) UCF"
    click_button "Save picks"
    pick "Final", 0, "Georgia"
    click_button "Save picks"

    expect(page).to have_text "7 of 7 picks made"
    within(".round[data-round='Champion']") { expect(page).to have_text "Georgia" }
    expect(entry.picks.find_by!(slot: slot("Final")).entrant.name).to eq "Georgia"
  end

  scenario "saving with nothing chosen" do
    visit entry_path(entry)
    click_button "Save picks"
    expect(page).to have_text "Picks saved"
    expect(page).to have_text "0 of 7 picks made"
  end

  scenario "malformed picks are ignored" do
    page.driver.submit :patch, entry_path(entry), picks: { slot("Final").id => ["1"], slot("Semifinals").id => { "a" => "1" } }
    expect(page).to have_text "Picks saved"
    expect(entry.picks.where.not(entrant_id: nil)).to be_empty
  end

  scenario "changing an early pick clears the later picks that depended on it" do
    clemson, alabama = tournament.entrants.where(name: ["Clemson", "Alabama"]).order(:id)
    entry.assign_picks(slot("Quarterfinals").id => clemson.id, slot("Semifinals").id => clemson.id, slot("Final").id => clemson.id)

    visit entry_path(entry)
    pick "Quarterfinals", 0, "Alabama"
    click_button "Save picks"

    expect(entry.picks.find_by!(slot: slot("Quarterfinals")).entrant).to eq alabama
    expect(entry.picks.find_by!(slot: slot("Semifinals")).entrant).to be_nil
    expect(entry.picks.find_by!(slot: slot("Final")).entrant).to be_nil
    within(matchup("Semifinals", 0)) { expect(page).to have_field "Alabama", checked: false }
  end

  scenario "picks that don't fit the bracket are dropped" do
    clemson, ucf = tournament.entrants.where(name: ["Clemson", "UCF"]).order(:id)
    page.driver.submit :patch, entry_path(entry), picks: {
      slot("Quarterfinals").id => ucf.id,
      slot("Quarterfinals", 3).id => ucf.id,
      slot("Semifinals").id => clemson.id,
      slot("Final").id => ucf.id
    }

    expect(page).to have_text "Picks saved"
    expect(entry.picks.find_by!(slot: slot("Quarterfinals")).entrant).to be_nil
    expect(entry.picks.find_by!(slot: slot("Quarterfinals", 3)).entrant).to eq ucf
    expect(entry.picks.find_by!(slot: slot("Semifinals")).entrant).to be_nil
    expect(entry.picks.find_by!(slot: slot("Final")).entrant).to be_nil
  end
end
