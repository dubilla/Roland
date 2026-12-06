require "rails_helper"

RSpec.feature "Standings", type: :feature do
  let(:user) { create :user, email: "me@example.com" }
  let(:rival) { create :user, email: "rival@example.com" }
  let(:tournament) { create :tournament, name: "French Open", starts_at: 1.day.from_now }
  let(:group_tournament) { create :group_tournament, group: create(:group), tournament: tournament }
  let!(:mine) { create :entry, name: "My Bracket", user: user, group_tournament: group_tournament }
  let!(:theirs) { create :entry, name: "Their Bracket", user: rival, group_tournament: group_tournament }

  let(:entrants) { tournament.entrants.index_by(&:name) }
  let(:semis) { tournament.slots.where(name: "Semifinals").order(:id) }
  let(:final) { tournament.slots.find_by!(name: "Final") }

  before do
    Draw.new(tournament: tournament, entrants: "Ana\nBea\nCy\nDee").save
    mine.assign_picks(semis[0].id => entrants["Ana"].id, semis[1].id => entrants["Cy"].id, final.id => entrants["Ana"].id)
    theirs.assign_picks(semis[0].id => entrants["Bea"].id, semis[1].id => entrants["Cy"].id, final.id => entrants["Cy"].id)
    login_as(user, scope: :user)
  end

  scenario "brackets are listed without points before picks lock" do
    visit group_tournament_path(group_tournament)
    expect(page).to have_css "[aria-label=Brackets]"
    expect(page).to have_no_css "[aria-label=Standings]"
  end

  scenario "after lock the pool ranks brackets as results come in" do
    tournament.update!(starts_at: 1.minute.ago)
    semis[0].matchup.record_winner(entrants["Ana"].id)
    semis[1].matchup.record_winner(entrants["Cy"].id)

    visit group_tournament_path(group_tournament)
    rows = all("[aria-label=Standings] tbody tr").map { |tr| tr.all("td").map(&:text).map(&:squish) }
    expect(rows).to eq [
      ["1", "My Bracket Yours me@example.com", "20", "40"],
      ["2", "Their Bracket rival@example.com", "10", "30"]
    ]

    click_link "Their Bracket"
    expect(page).to have_css ".page-header strong", text: "10 points"
    expect(page).to have_text "2nd of 2 · 30 max · by rival@example.com"
  end
end
