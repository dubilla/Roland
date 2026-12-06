require "rails_helper"

RSpec.feature "Accounts", type: :feature do
  scenario "a visitor signs up and lands on their groups" do
    visit new_user_registration_path
    fill_in "Email", with: "new.player@example.com"
    fill_in "Password", with: "longenough"
    fill_in "Password confirmation", with: "longenough"
    click_button "Sign up"

    expect(page).to have_text "Welcome to Roland."
    expect(page).to have_current_path root_path
    expect(User.find_by(email: "new.player@example.com")).to be_present
  end

  scenario "a user resets a forgotten password and signs in with the new one" do
    create :user, email: "forgetful@example.com", password: "oldpassword"

    visit new_user_password_path
    fill_in "Email", with: "forgetful@example.com"
    click_button "Send reset link"
    expect(page).to have_text "Check your email for a link to reset your password."

    mail = ActionMailer::Base.deliveries.last
    expect(mail.to).to eq ["forgetful@example.com"]
    reset_path = mail.body.encoded[%r{http://www\.example\.com(/users/password/edit\?reset_password_token=[^"]+)}, 1]
    visit reset_path

    fill_in "New password", with: "newpassword"
    fill_in "Confirm new password", with: "newpassword"
    click_button "Save password"
    expect(page).to have_text "Password changed."

    Capybara.reset_sessions!
    visit new_user_session_path
    fill_in "Email", with: "forgetful@example.com"
    fill_in "Password", with: "newpassword"
    click_button "Sign in"
    expect(page).to have_text "Signed in."
  end
end
