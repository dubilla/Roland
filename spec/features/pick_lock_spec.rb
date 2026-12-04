require "rails_helper"

RSpec.feature "Pick lock", type: :feature do
  let(:me) { create :user }
  let(:tournament) { create :tournament, name: "Australian Open", starts_at: Time.zone.parse("2027-01-16 19:00") }
  let(:group_tournament) { create :group_tournament, group: create(:group), tournament: tournament }
  let(:slot) { create :slot, tournament: tournament, name: "Final" }
  let(:matchup) { create :matchup, slot: slot }
  let(:sinner) { create :entrant, tournament: tournament, player: create(:player, first_name: "Jannik", last_name: "Sinner") }
  let(:alcaraz) { create :entrant, tournament: tournament, player: create(:player, first_name: "Carlos", last_name: "Alcaraz") }
  let!(:opponents) { [sinner, alcaraz].map { |e| create :opponent, matchup: matchup, entrant: e } }
  let!(:entry) { create :entry, name: "My Bracket", user: me, group_tournament: group_tournament }
  let!(:pick) { create :pick, entry: entry, slot: slot, entrant: sinner }

  before { login_as(me, scope: :user) }

  context "before the start time" do
    around { |example| travel_to(Time.zone.parse("2027-01-15 12:00")) { example.run } }

    scenario "i see when picks lock and can still change them" do
      visit group_tournament_path(group_tournament)
      expect(page).to have_css "time[datetime='2027-01-16T19:00:00-05:00']", text: "Sat Jan 16, 7:00 PM ET"
      expect(page).to have_text "Picks lock Sat Jan 16, 7:00 PM ET"
      expect(page).to have_button "Delete"

      click_link "View"
      expect(page).to have_text "Picks lock Sat Jan 16, 7:00 PM ET"
      expect(page).to have_link "Edit Pick"
    end
  end

  context "once the start time has passed" do
    around { |example| travel_to(Time.zone.parse("2027-01-16 19:00")) { example.run } }

    scenario "my picks and entry are locked" do
      visit group_tournament_path(group_tournament)
      expect(page).to have_text "Picks locked"
      expect(page).to have_no_button "Delete"

      click_link "View"
      expect(page).to have_text "Picks locked"
      expect(page).to have_no_link "Edit Pick"

      visit edit_pick_path(pick)
      expect(page).to have_current_path entry_path(entry)
      expect(page).to have_text "Picks are locked."

      page.driver.submit :patch, pick_path(pick), pick: { entrant_id: alcaraz.id }
      expect(page).to have_text "Picks are locked."
      expect(pick.reload.entrant).to eq sinner

      page.driver.submit :delete, group_tournament_entry_path(group_tournament, entry), {}
      expect(page).to have_text "Picks are locked, so entries can't be deleted."
      expect(Entry.exists?(entry.id)).to be true
    end

    scenario "nobody can create a new entry" do
      entry.destroy

      visit group_tournament_path(group_tournament)
      expect(page).to have_no_link "Create an entry"

      visit new_group_tournament_entry_path(group_tournament)
      expect(page).to have_text "Picks are locked, so new entries can't be created."

      page.driver.submit :post, group_tournament_entries_path(group_tournament), entry: { name: "Late Bracket" }
      expect(page).to have_text "Picks are locked, so new entries can't be created."
      expect(group_tournament.entries.count).to eq 0
    end
  end

  scenario "an admin locks picks early by hand" do
    travel_to(Time.zone.parse("2027-01-15 12:00")) do
      tournament.update!(locked: true)

      page.driver.submit :patch, pick_path(pick), pick: { entrant_id: alcaraz.id }
      expect(page).to have_text "Picks are locked."
      expect(pick.reload.entrant).to eq sinner
    end
  end
end
