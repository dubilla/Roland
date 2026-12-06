require "rails_helper"

RSpec.feature "Picking a bracket in the browser", type: :feature, js: true do
  let(:user) { create :user }
  let(:tournament) { create :tournament, name: "Small Open", starts_at: 1.day.from_now }
  let(:group_tournament) { create :group_tournament, group: create(:group), tournament: tournament }
  let!(:entry) { create :entry, name: "My First", user: user, group_tournament: group_tournament }

  before do
    Draw.new(tournament: tournament, entrants: ["1 Clemson", "Alabama", "Georgia", "Oklahoma", "Ohio State", "USC", "Auburn", "2 UCF"].join("\n")).save
    login_as(user, scope: :user)
    visit entry_path(entry)
  end

  def matchup(round, index)
    find_all(".round[data-round='#{round}'] section", minimum: index + 1)[index]
  end

  def pick(round, index, name)
    within(matchup(round, index)) { choose name }
  end

  def champion
    find(".round[data-round='Champion'] [data-champion-of]")
  end

  scenario "a pick moves the winner into the next round right away" do
    within(matchup("Semifinals", 0)) { expect(page).to have_field type: "radio", disabled: true, count: 2 }

    pick "Quarterfinals", 0, "(1) Clemson"

    within(matchup("Semifinals", 0)) do
      expect(page).to have_field "(1) Clemson", type: "radio", disabled: false
      expect(page).to have_field type: "radio", disabled: true, count: 1
    end
    expect(page).to have_text "1 of 7 picks made"
  end

  scenario "filling out the bracket updates the count and the champion" do
    pick "Quarterfinals", 0, "(1) Clemson"
    pick "Quarterfinals", 1, "Georgia"
    pick "Quarterfinals", 2, "USC"
    pick "Quarterfinals", 3, "(2) UCF"
    pick "Semifinals", 0, "Georgia"
    pick "Semifinals", 1, "(2) UCF"
    pick "Final", 0, "Georgia"

    expect(page).to have_text "7 of 7 picks made"
    expect(champion).to have_text "Georgia"

    click_button "Save picks"
    expect(page).to have_text "Picks saved"
    expect(entry.picks.joins(:slot).where(slots: { name: "Final" }).first.entrant.name).to eq "Georgia"
  end

  scenario "changing an earlier pick clears the later picks that depended on it" do
    pick "Quarterfinals", 0, "(1) Clemson"
    pick "Quarterfinals", 1, "Georgia"
    pick "Semifinals", 0, "(1) Clemson"
    pick "Quarterfinals", 2, "USC"
    pick "Quarterfinals", 3, "(2) UCF"
    pick "Semifinals", 1, "(2) UCF"
    pick "Final", 0, "(1) Clemson"
    expect(champion).to have_text "Clemson"
    expect(page).to have_text "7 of 7 picks made"

    pick "Quarterfinals", 0, "Alabama"

    within(matchup("Semifinals", 0)) do
      expect(page).to have_unchecked_field "Alabama"
      expect(page).to have_no_text "Clemson"
    end
    within(matchup("Final", 0)) do
      expect(page).to have_field type: "radio", disabled: true, count: 1
      expect(page).to have_unchecked_field "(2) UCF"
    end
    expect(champion.text).to be_empty
    expect(page).to have_text "5 of 7 picks made"
  end

  scenario "the round strip jumps to a round and marks it" do
    expect(page).to have_css "[data-bracket-jump='Quarterfinals'][aria-current='true']"

    click_button "Final"

    expect(page).to have_css "[data-bracket-jump='Final'][aria-current='true']"
    expect(page).to have_no_css "[data-bracket-jump='Quarterfinals'][aria-current='true']"
  end
end
