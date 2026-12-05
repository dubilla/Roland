require "rails_helper"

RSpec.feature "Pasting in a draw", type: :feature do
  let(:admin) { create :admin }
  let(:user) { create :user }
  let!(:tournament) { create :tournament, name: "Australian Open" }
  let(:draw) do
    <<~DRAW
      1 Jannik Sinner
      Qualifier
      Learner Tien
      8 Holger Rune
      5 Jack Draper
      Joao Fonseca
      Alex de Minaur
      2 Carlos Alcaraz
    DRAW
  end

  scenario "an admin pastes in a draw and a user picks from it" do
    login_as(admin, scope: :user)
    visit "/admin/tournaments"
    click_link "Paste in the draw"
    fill_in "Entrants", with: "Only\nThree\nLines"
    click_button "Save draw"
    expect(page).to have_text "A draw needs 2, 4, 8, 16, 32, 64 or 128 entrants, one per line. This one has 3."

    fill_in "Entrants", with: draw
    click_button "Save draw"
    expect(page).to have_text "Draw saved: 8 entrants."
    expect(page).to have_link "(1) Jannik Sinner v Qualifier"
    expect(page).to have_link "Alex de Minaur v (2) Carlos Alcaraz"
    expect(page).to have_no_link "Paste in the draw"
    visit "/admin/tournaments"
    expect(page).to have_link "View draw", href: tournament_path(tournament)
    visit new_tournament_draw_path(tournament)
    expect(page).to have_current_path tournament_path(tournament)
    expect(page).to have_text "Australian Open already has a draw."
    logout(:user)

    group_tournament = create :group_tournament, group: create(:group), tournament: tournament
    login_as(user, scope: :user)
    visit group_tournament_path(group_tournament)
    click_link "Fill out a bracket", match: :first
    fill_in "Bracket name", with: "My AO"
    click_button "Start picking"
    entry = Entry.find_by!(name: "My AO")

    visit group_tournament_entry_path(group_tournament, entry)
    expect(page).to have_text "Quarterfinals"
    within(first(".round[data-round='Quarterfinals'] section")) do
      expect(page.all(".contender-name").map(&:text)).to eq ["(1) Jannik Sinner", "Qualifier"]
      choose "(1) Jannik Sinner"
    end
    click_button "Save picks"

    within(first(".round[data-round='Semifinals'] section")) do
      expect(page).to have_field "(1) Jannik Sinner", checked: false
    end
    final = tournament.slots.find_by!(name: "Final")
    expect(entry.picks.find_by!(slot: final).entrant).to be_nil
  end

  scenario "a non-admin cannot paste in a draw" do
    login_as(user, scope: :user)
    visit tournament_path(tournament)
    expect(page).to have_no_link "Paste in the draw"

    visit new_tournament_draw_path(tournament)
    expect(page).to have_current_path groups_path
    expect(page).to have_text "Only admins can do that."

    page.driver.submit :post, tournament_draw_path(tournament), draw: { entrants: draw }
    expect(page).to have_current_path groups_path
    expect(tournament.slots).to be_empty
  end
end
