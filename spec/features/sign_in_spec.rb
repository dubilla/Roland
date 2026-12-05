require "rails_helper"

RSpec.feature "Sign in", type: :feature do
  let!(:user) { create :user, email: "jason.day@golf.com", password: "asdfjkl" }
  let!(:group) { create :group, name: "Open Group" }

  scenario "a logged-out visitor is sent to sign in, then back to the page they wanted" do
    visit group_path(group)
    expect(page).to have_current_path new_user_session_path
    expect(page).to have_text "You need to sign in or sign up before continuing."

    fill_in "Email", with: "jason.day@golf.com"
    fill_in "Password", with: "asdfjkl"
    click_button "Sign in"

    expect(page).to have_current_path group_path(group)
    expect(page).to have_text "Open Group"
  end

  scenario "a logged-out visitor can reach sign-up and password reset" do
    visit new_user_registration_path
    expect(page).to have_current_path new_user_registration_path

    visit new_user_password_path
    expect(page).to have_current_path new_user_password_path
  end

  scenario "a logged-out visitor cannot change data" do
    page.driver.submit :post, groups_path, group: { name: "Sneaky" }
    expect(page).to have_current_path new_user_session_path
    expect(Group.where(name: "Sneaky")).to be_empty
  end
end
