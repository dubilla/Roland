require "rails_helper"

RSpec.feature "Matchups", type: :feature do
  let(:admin) { create :admin }
  let(:user) { create :user }
  let(:tournament) { create :tournament, name: "French Open", starts_at: 1.day.ago }
  let(:group_tournament) { create :group_tournament, group: create(:group), tournament: tournament }
  let!(:entry) { create :entry, name: "My Bracket", user: user, group_tournament: group_tournament }

  let(:entrants) { tournament.entrants.index_by(&:name) }
  let(:semis) { tournament.slots.where(name: "Semifinals").order(:id) }
  let(:final) { tournament.slots.find_by!(name: "Final") }

  before do
    Draw.new(tournament: tournament, entrants: "(1) Steffi Graf\nVenus Williams\nMonica Seles\n(2) Gabriela Sabatini").save
    entry.assign_picks(semis[0].id => entrants["Steffi Graf"].id, semis[1].id => entrants["Monica Seles"].id, final.id => entrants["Steffi Graf"].id)
  end

  scenario "winners move into the next round and brackets score as results come in" do
    login_as(admin, scope: :user)
    visit tournament_path(tournament)
    within("[role=region][aria-label=Semifinals]") { expect(page).to have_text "(1) Steffi Graf v Venus Williams" }
    expect(page).to have_no_css "h2", text: "Final"

    mark "(1) Steffi Graf v Venus Williams", "(1) Steffi Graf"
    expect(page).to have_text "Result saved"
    within("tr", text: "(1) Steffi Graf v Venus Williams") { expect(page).to have_css ".badge-success", text: "(1) Steffi Graf" }
    expect(page).to have_css "h2", text: "Final"
    expect(page).to have_text "(1) Steffi Graf v TBD"
    expect(page).to have_no_link "(1) Steffi Graf v TBD"

    mark "Monica Seles v (2) Gabriela Sabatini", "(2) Gabriela Sabatini"
    mark "(1) Steffi Graf v (2) Gabriela Sabatini", "(1) Steffi Graf"
    within("tr", text: "(1) Steffi Graf v (2) Gabriela Sabatini") { expect(page).to have_css ".badge-success", text: "(1) Steffi Graf" }

    login_as(user, scope: :user)
    visit group_tournament_entry_path(group_tournament, entry)
    expect(page).to have_css ".badge", text: "30 points"
  end

  scenario "fixing a result takes the wrong winner back out of the next round" do
    login_as(admin, scope: :user)
    visit tournament_path(tournament)
    mark "(1) Steffi Graf v Venus Williams", "Venus Williams"
    expect(page).to have_text "Venus Williams v TBD"

    mark "(1) Steffi Graf v Venus Williams", "(1) Steffi Graf"
    expect(page).to have_text "(1) Steffi Graf v TBD"
    expect(page).to have_no_text "Venus Williams v TBD"

    mark "(1) Steffi Graf v Venus Williams", "No result yet"
    expect(page).to have_no_css "h2", text: "Final"
  end

  scenario "a result that can't be saved shows the form again" do
    login_as(admin, scope: :user)
    visit tournament_path(tournament)
    click_link "(1) Steffi Graf v Venus Williams"
    page.driver.submit :patch, matchup_path(semis[0].matchup), matchup: { winner_id: entrants["Monica Seles"].id }
    expect(page.status_code).to eq 422
    expect(page).to have_text "Winner has to be one of the two players"
    expect(page).to have_button "Save result"
  end

  scenario "a request without a winner changes nothing" do
    login_as(admin, scope: :user)
    semis[0].matchup.record_winner(entrants["Steffi Graf"].id)
    page.driver.submit :patch, matchup_path(semis[0].matchup), {}
    expect(page.status_code).to eq 400
    expect(semis[0].matchup.reload.winner.entrant.name).to eq "Steffi Graf"
  end

  scenario "results can't be marked before picks lock" do
    tournament.update!(starts_at: 1.day.from_now)
    login_as(admin, scope: :user)
    visit tournament_path(tournament)
    expect(page).to have_text "(1) Steffi Graf v Venus Williams"
    expect(page).to have_no_link "(1) Steffi Graf v Venus Williams"
  end

  def mark(match, winner)
    click_link match
    choose winner
    click_button "Save result"
  end
end
