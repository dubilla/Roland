require "rails_helper"

RSpec.feature "Admin access", type: :feature do
  let(:user) { create :user }
  let(:admin) { create :admin }
  let!(:group) { create :group, name: "Open Group" }
  let!(:tournament) { create :tournament, name: "French Open", starts_at: 1.day.from_now }
  let(:slot) { create :slot, tournament: tournament }
  let(:matchup) { create :matchup, slot: slot }
  let(:steffi) { create :player, first_name: "Steffi", last_name: "Graff" }
  let(:venus) { create :player, first_name: "Venus", last_name: "Williams" }
  let!(:opponent1) { create :opponent, matchup: matchup, entrant: create(:entrant, player: steffi, tournament: tournament) }
  let!(:opponent2) { create :opponent, matchup: matchup, entrant: create(:entrant, player: venus, tournament: tournament) }

  context "i am a non-admin" do
    before { login_as(user, scope: :user) }

    scenario "the Trestle admin turns me away" do
      ["/admin", "/admin/tournaments", "/admin/entrants", "/admin/opponents"].each do |path|
        visit path
        expect(page).to have_current_path groups_path
        expect(page).to have_text "Only admins can do that."
      end
    end

    scenario "i cannot change data through the Trestle admin" do
      page.driver.submit :post, "/admin/tournaments", tournament: { name: "Sneaky Open" }
      expect(page).to have_current_path groups_path
      expect(Tournament.where(name: "Sneaky Open")).to be_empty

      page.driver.submit :patch, "/admin/tournaments/#{tournament.id}", tournament: { name: "Renamed" }
      expect(page).to have_current_path groups_path
      expect(tournament.reload.name).to eq "French Open"

      page.driver.submit :delete, "/admin/tournaments/#{tournament.id}", {}
      expect(page).to have_current_path groups_path
      expect(Tournament.exists?(tournament.id)).to be true
    end

    scenario "i see matchups but cannot mark a winner" do
      visit tournament_path(tournament)
      expect(page).to have_text "Steffi Graff v Venus Williams"
      expect(page).to have_no_link "Steffi Graff v Venus Williams"

      visit edit_matchup_path(matchup)
      expect(page).to have_current_path groups_path
      expect(page).to have_text "Only admins can do that."

      page.driver.submit :patch, matchup_path(matchup),
        matchup: { opponents_attributes: { "0" => { id: opponent2.id, winner: "1" } } }
      expect(page).to have_current_path groups_path
      expect(opponent2.reload.winner).to be_falsey
    end

    scenario "i cannot create a group or add a tournament to one" do
      visit new_group_path
      expect(page).to have_current_path groups_path

      page.driver.submit :post, groups_path, group: { name: "Sneaky" }
      expect(page).to have_current_path groups_path
      expect(Group.where(name: "Sneaky")).to be_empty

      page.driver.submit :post, group_tournaments_path, group_id: group.id, tournament_id: tournament.id
      expect(page).to have_current_path groups_path
      expect(GroupTournament.where(group: group)).to be_empty
    end

    scenario "i cannot set up entrants or opponents" do
      [new_entrant_path, entrants_path, new_opponent_path, opponents_path].each do |path|
        visit path
        expect(page).to have_current_path groups_path
      end

      expect {
        page.driver.submit :post, entrants_path, entrant: { player_id: steffi.id, tournament_id: tournament.id }
      }.not_to change(Entrant, :count)
      expect(page).to have_current_path groups_path

      expect {
        page.driver.submit :post, opponents_path, opponent: { matchup_id: matchup.id, entrant_id: opponent1.entrant_id }
      }.not_to change(Opponent, :count)
      expect(page).to have_current_path groups_path
    end
  end

  context "i am an admin" do
    before { login_as(admin, scope: :user) }

    scenario "i can open the Trestle admin" do
      visit "/admin/tournaments"
      expect(page).to have_current_path "/admin/tournaments"
      expect(page).to have_text "French Open"
    end

    scenario "i can reach the entrant and opponent setup pages" do
      [new_entrant_path, entrants_path, new_opponent_path, opponents_path].each do |path|
        visit path
        expect(page).to have_current_path path
      end
    end
  end

  scenario "a logged-out visitor is sent to sign in from the Trestle admin" do
    visit "/admin/tournaments"
    expect(page).to have_current_path new_user_session_path
  end
end
