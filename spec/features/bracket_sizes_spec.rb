require "rails_helper"

RSpec.feature "Brackets of any size", type: :feature do
  let(:user) { create :user }
  let(:tournament) { create :tournament, name: "Small Open" }
  let(:group_tournament) { create :group_tournament, group: create(:group), tournament: tournament }

  def paste_draw(lines)
    Draw.new(tournament: tournament, entrants: lines.join("\n")).save
  end

  scenario "a user fills out a 4-entrant bracket" do
    paste_draw(["1 Ana", "Bea", "Cy", "2 Dee"])
    login_as(user, scope: :user)
    visit group_tournament_path(group_tournament)
    click_link "Create an entry"
    fill_in "Name", with: "Tiny"
    click_button "Create Entry"
    entry = Entry.find_by!(name: "Tiny")

    visit group_tournament_entry_path(group_tournament, entry)
    expect(page).to have_css ".round-name", text: "Semifinals"
    expect(page).to have_css ".round-name", text: "Final"
    expect(page).to have_css ".round-name", text: "Champion"

    within ".round[data-round='Final']" do
      click_link "Edit Pick", match: :first
    end
    expect(page).to have_text "Pick for Semifinals"
    select "(1) Ana", from: "Winner"
    click_button "Make Pick"

    within ".round[data-round='Champion']" do
      click_link "Edit Pick"
    end
    expect(page).to have_text "Pick for Final"
    select "(1) Ana", from: "Winner"
    click_button "Make Pick"

    within ".round[data-round='Champion']" do
      expect(page).to have_text "(1) Ana"
    end
  end

  scenario "a user sees every round of a 128-entrant bracket" do
    paste_draw((1..128).map { |i| "Player #{i}" })
    entry = create :entry, name: "Big", user: user, group_tournament: group_tournament
    tournament.slots.each { |slot| entry.picks.create!(slot: slot) }

    login_as(user, scope: :user)
    visit group_tournament_entry_path(group_tournament, entry)
    expect(page.all(".round-name").map(&:text)).to eq [
      "Round of 128", "Round of 64", "Round of 32", "Round of 16", "Quarterfinals", "Semifinals", "Final", "Champion"
    ]
    expect(page).to have_css ".round[data-round='Round of 128'] section", count: 64
    expect(page).to have_link "Edit Pick", count: 127
  end
end
