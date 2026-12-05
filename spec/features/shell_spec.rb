require "rails_helper"

RSpec.feature "App shell", type: :feature do
  scenario "a visitor who isn't signed in sees sign-in and sign-up links" do
    visit new_user_session_path

    within "header.site-header" do
      expect(page).to have_link "Roland"
      expect(page).to have_link "Sign in"
      expect(page).to have_link "Sign up"
      expect(page).to have_no_link "Your groups"
      expect(page).to have_no_button "Sign out"
    end
  end

  scenario "a signed-in user reaches their groups and signs out from the header" do
    login_as(create(:user), scope: :user)
    visit tournaments_path

    within "header.site-header" do
      expect(page).to have_no_link "Admin"
      click_link "Your groups"
    end
    expect(page).to have_current_path groups_path

    within("header.site-header") { click_button "Sign out" }
    expect(page).to have_current_path new_user_session_path
    expect(page).to have_css ".flash-notice", text: "Signed out successfully."
  end

  scenario "an admin sees a link to the admin" do
    login_as(create(:admin), scope: :user)
    visit groups_path

    within("header.site-header") { expect(page).to have_link "Admin", href: "/admin" }
  end

  scenario "flash messages render in the shell" do
    login_as(create(:user), scope: :user)
    visit api_tokens_path

    expect(page).to have_css ".flash-alert", text: "Only admins can do that."
  end
end
