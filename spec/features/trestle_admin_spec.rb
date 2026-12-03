require "rails_helper"

RSpec.feature "Trestle admin", type: :feature do
  let(:admin) { create :admin }
  let!(:tournament) { create :tournament, name: "Australian Open" }

  before do
    Draw.new(tournament: tournament, entrants: "1 Jannik Sinner\nQualifier").save
    login_as(admin, scope: :user)
  end

  scenario "an admin can open every admin index page" do
    visit "/admin/tournaments"
    expect(page).to have_text "Australian Open"

    visit "/admin/entrants"
    expect(page).to have_text "Jannik Sinner"

    visit "/admin/opponents"
    expect(page.status_code).to eq 200
  end

  scenario "an admin can create a tournament" do
    visit "/admin/tournaments/new"
    fill_in "Name", with: "Wimbledon"
    fill_in "Starts at (ET)", with: "2027-06-28T06:00"
    click_button "Save Tournament"

    expect(Tournament.find_by(name: "Wimbledon")).to be_present
  end
end
