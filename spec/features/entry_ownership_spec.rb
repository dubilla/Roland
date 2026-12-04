require "rails_helper"

RSpec.feature "Entry ownership", type: :feature do
  let(:me) { create :user, email: "me@test.com" }
  let(:rival) { create :user, email: "rival@test.com" }
  let(:tournament) { create :tournament, name: "Denver Open", locked: false }
  let(:group_tournament) { create :group_tournament, group: create(:group), tournament: tournament }
  let(:slot) { create :slot, tournament: tournament, name: "Final" }
  let(:matchup) { create :matchup, slot: slot }
  let(:nadal) { create :entrant, tournament: tournament, player: create(:player, first_name: "Rafael", last_name: "Nadal") }
  let(:federer) { create :entrant, tournament: tournament, player: create(:player, first_name: "Roger", last_name: "Federer") }
  let!(:opponents) { [nadal, federer].map { |e| create :opponent, matchup: matchup, entrant: e } }
  let!(:rival_entry) { create :entry, name: "Rival Bracket", user: rival, group_tournament: group_tournament }
  let!(:rival_pick) { create :pick, entry: rival_entry, slot: slot, entrant: nadal }

  before { login_as(me, scope: :user) }

  scenario "i cannot see someone else's entry before lock" do
    visit group_tournament_path(group_tournament)
    within("tr", text: "Rival Bracket") { expect(page).to have_no_link "View" }

    [group_tournament_entry_path(group_tournament, rival_entry), entry_path(rival_entry)].each do |path|
      visit path
      expect(page).to have_current_path group_tournament_path(group_tournament)
      expect(page).to have_text "You can see other entries once picks lock."
    end
  end

  scenario "i can see someone else's entry after lock, without edit links" do
    tournament.update!(locked: true)

    visit group_tournament_path(group_tournament)
    find("tr", text: "Rival Bracket").click_link("View")
    expect(page).to have_text "Rival Bracket Entry"
    expect(page).to have_no_link "Edit Pick"
  end

  scenario "i cannot delete someone else's entry" do
    visit group_tournament_path(group_tournament)
    within("tr", text: "Rival Bracket") { expect(page).to have_no_button "Delete" }

    [group_tournament_entry_path(group_tournament, rival_entry), entry_path(rival_entry)].each do |path|
      page.driver.submit :delete, path, {}
      expect(page).to have_current_path group_tournament_path(group_tournament)
      expect(page).to have_text "You can only delete your own entry."
    end
    expect(Entry.exists?(rival_entry.id)).to be true
  end

  scenario "i cannot change someone else's picks" do
    visit edit_pick_path(rival_pick)
    expect(page).to have_current_path group_tournament_path(group_tournament)
    expect(page).to have_text "You can only change your own picks."

    page.driver.submit :patch, pick_path(rival_pick), pick: { entrant_id: federer.id }
    expect(page).to have_text "You can only change your own picks."
    expect(rival_pick.reload.entrant).to eq nadal
  end
end
