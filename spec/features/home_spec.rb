require "rails_helper"

RSpec.feature "Home page", type: :feature do
  scenario "a visitor sees what Roland is and signs up from the home page" do
    visit root_path

    expect(page).to have_css "h1", text: "Call the whole draw."
    expect(page).to have_css ".step", count: 3

    within(".hero") { click_link "Sign up" }
    fill_in "Email", with: "first.timer@example.com"
    fill_in "Password", with: "longenough"
    fill_in "Password confirmation", with: "longenough"
    click_button "Sign up"

    expect(page).to have_current_path root_path
    expect(page).to have_css "h1", text: "Pools"
  end

  scenario "a visitor signs in from the home page and lands on their pools" do
    create :user, email: "regular@example.com", password: "longenough"
    visit root_path

    within(".hero") { click_link "Sign in" }
    fill_in "Email", with: "regular@example.com"
    fill_in "Password", with: "longenough"
    click_button "Sign in"

    expect(page).to have_current_path root_path
    expect(page).to have_css "h1", text: "Pools"
  end

  scenario "a signed-in user at the root sees their pools" do
    login_as(create(:user), scope: :user)
    visit root_path

    expect(page).to have_css "h1", text: "Pools"
    expect(page).to have_no_css ".hero"
    within("header.site-header") { expect(page).to have_link "Your pools" }
  end
end
