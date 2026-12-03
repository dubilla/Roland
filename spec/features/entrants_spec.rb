require 'rails_helper'

RSpec.feature "Entrants" do
  let(:admin) { create :admin }
  let!(:tournament) { create :tournament }
  let!(:player) { create :player, first_name: "Rafael", last_name: "Nadal" }

  before { login_as(admin, scope: :user) }

  scenario "an admin who leaves out the tournament sees the form again" do
    visit new_entrant_path
    select player.name, from: "entrant_player_id"
    click_button "Create Entrant"

    expect(page).to have_select("entrant_tournament_id")
    expect(Entrant.count).to eq 0
  end
end
