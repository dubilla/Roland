require "rails_helper"

RSpec.feature "Entries", type: :feature do
  let(:user) { create :user, email: 'jason.day@golf.com' }
  let(:group) { create :group, name: 'Pool' }
  let(:tournament) { create :tournament, name: 'Denver Open', locked: false }
  let!(:slot) { create :slot, tournament: tournament }
  let(:group_tournament) { create :group_tournament, group: group, tournament: tournament }
  let!(:nadal_entrant) { create :entrant, player: nadal }
  let!(:federer_entrant) { create :entrant, player: federer }
  let!(:del_potro_entrant) { create :entrant, player: del_potro }
  let!(:murray_entrant) { create :entrant, player: murray }
  let!(:nadal) { create :player, first_name: "Rafael", last_name: "Nadal" }
  let!(:federer) { create :player, first_name: "Rodger", last_name: "Federer" }
  let!(:del_potro) { create :player, first_name: "Juan", last_name: "Del Potro" }
  let!(:murray) { create :player, first_name: "Andy", last_name: "Murray" }

  context "with no existing entries" do
    scenario "creating and deleting entries" do
      as_a_user_i_login user
      and_i_visit_a_group_tournament_page
      i_can_create_an_entry
      and_land_on_my_bracket_to_start_picking
      and_see_my_entry_listed_on_the_pool_page
      and_i_cannot_create_another_entry
      i_can_delete_my_entry
      and_i_no_longer_see_it
    end

    def i_can_create_an_entry
      click_link 'Fill out a bracket', match: :first
      expect(page).to have_text 'Name your bracket'
      fill_in 'Bracket name', with: 'my entry'
      click_button 'Start picking'
    end

    def and_land_on_my_bracket_to_start_picking
      expect(page).to have_current_path entry_path(Entry.find_by!(name: 'my entry'))
      expect(page).to have_css 'h1', text: 'my entry'
      expect(page).to have_button 'Save picks'
    end

    def and_see_my_entry_listed_on_the_pool_page
      click_link 'Pool · Denver Open'
      expect(page).to have_text 'my entry'
    end

    def and_i_cannot_create_another_entry
      expect(page).to have_no_link "Fill out a bracket"
    end

    def i_can_delete_my_entry
      click_button 'Delete'
    end

    def and_i_no_longer_see_it
      expect(page).to have_text 'Denver Open'
      expect(page).to have_no_text 'My entry'
    end
  end

  context "with an existing, unlocked entry" do
    let!(:entry) { create :entry, name: "My Bracket", user: user, group_tournament: group_tournament }
    let!(:slot1) { create :slot, tournament: tournament, name: "Matchup 1" }
    let!(:slot2) { create :slot, tournament: tournament, name: "Matchup 2" }
    let!(:matchup1) { create :matchup, slot: slot1 }
    let!(:matchup2) { create :matchup, slot: slot2 }
    let!(:pick_for_slot1) { create :pick, entry: entry, slot: slot1, entrant: nadal_entrant }
    let!(:pick_for_slot2) { create :pick, entry: entry, slot: slot2, entrant: federer_entrant }

    scenario "updating an entry with picks" do
      as_a_user_i_login user
      given_i_have_an_entry
      and_i_visit_a_group_tournament_page
      and_i_click_on_the_link_to_my_entry
      i_see_my_bracket
    end

    def given_i_have_an_entry
      #no-op
    end

    def and_i_click_on_the_link_to_my_entry
      find("tr, li", text: entry.name).first("a").click
    end

    def i_see_my_bracket
      expect(page).to have_css "h1", text: "My Bracket"
      expect(page).to have_button "Save picks"
    end
  end

  context "with locked entry" do
    let(:tournament) { create :tournament, name: 'Denver Open', locked: true }
    let!(:entry) { create :entry, name: "My Bracket", user: user, group_tournament: group_tournament }
    let!(:slot1) { create :slot, tournament: tournament, name: "Round 1 - Game 1", parent: slot5 }
    let!(:slot2) { create :slot, tournament: tournament, name: "Round 1 - Game 2", parent: slot5 }
    let!(:slot3) { create :slot, tournament: tournament, name: "Round 1 - Game 3" }
    let!(:slot5) { create :slot, tournament: tournament, name: "Round 2 - Game 1" }
    let!(:matchup1) { create :matchup, slot: slot1 }
    let!(:matchup2) { create :matchup, slot: slot2 }
    let!(:matchup1_opponent1) { create :opponent, matchup: matchup1, entrant: nadal_entrant, winner: true }
    let!(:matchup1_opponent2) { create :opponent, matchup: matchup1, entrant: federer_entrant, winner: false }
    let!(:matchup2_opponent1) { create :opponent, matchup: matchup2, entrant: del_potro_entrant, winner: false }
    let!(:matchup2_opponent2) { create :opponent, matchup: matchup2, entrant: murray_entrant, winner: true }
    let!(:pick_for_slot1) { create :pick, entry: entry, slot: slot1, entrant: nadal_entrant }
    let!(:pick_for_slot2) { create :pick, entry: entry, slot: slot2, entrant: del_potro_entrant }

    scenario "updating an entry with picks" do
      as_a_user_i_login user
      given_i_have_an_entry
      and_i_visit_a_group_tournament_page
      and_i_click_on_the_link_to_my_entry
      i_see_my_bracket
      and_i_see_winners
      and_i_see_losers
      and_i_see_a_score
    end

    def i_see_my_bracket
      expect(page).to have_css "h1", text: "My Bracket"
    end

    def and_i_see_winners
      within ".round[data-round='Final']" do
        within ".entrant-name", text: "Rafael Nadal" do
          expect(page).to have_text "Won"
        end
      end
    end

    def and_i_see_losers
      within ".round[data-round='Final']" do
        within ".entrant-name", text: "Juan Del Potro" do
          expect(page).to have_text "Lost"
        end
      end
    end

    def and_i_see_a_score
      expect(page).to have_css ".page-header strong", text: "10 points"
    end
  end

  def given_i_have_an_entry
    #no-op
  end

  def and_i_click_on_the_link_to_my_entry
    find("tr, li", text: entry.name).first("a").click
  end

  def as_a_user_i_login user
    login_as(user, scope: :user)
  end

  def and_i_visit_a_group_tournament_page
    visit group_tournament_path group_tournament
  end
end
