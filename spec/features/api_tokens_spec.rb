require "rails_helper"

RSpec.feature "API tokens", type: :feature do
  scenario "an admin creates a token, sees it once and revokes it" do
    admin = create :admin
    login_as(admin, scope: :user)
    visit groups_path
    click_link "API tokens"

    fill_in "Name", with: "My laptop"
    click_button "Create token"
    plaintext = find(".new-token pre", match: :first).text
    expect(ApiToken.authenticate(plaintext).user).to eq admin

    visit api_tokens_path
    expect(page).to have_no_text plaintext
    within("tr", text: "My laptop") { expect(page).to have_text "Never" }

    within("tr", text: "My laptop") { click_button "Revoke" }
    expect(page).to have_text "Token revoked."
    expect(ApiToken.authenticate(plaintext)).to be_nil
  end

  scenario "a non-admin can't open the token page" do
    login_as(create(:user), scope: :user)
    visit api_tokens_path
    expect(page).to have_text "Only admins can do that."
  end
end
