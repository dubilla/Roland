require "rails_helper"

RSpec.feature "Styleguide", type: :feature do
  scenario "an admin sees every component in both accents" do
    login_as(create(:admin), scope: :user)
    visit styleguide_path

    expect(page).to have_css "h1", text: "Styleguide"
    expect(page).to have_css ".sg-panel[data-accent='clay']", count: 14
    expect(page).to have_css ".sg-panel[data-accent='volleyball']", count: 14
    within first(".sg-panel[data-accent='volleyball']", minimum: 1) do
      expect(page).to have_text "--accent"
      expect(page).to have_text "--color-border-strong"
      expect(page).to have_text "--tap-target"
    end
    expect(page).to have_css ".form-field-invalid .form-field-error", text: "Group name can't be blank", count: 2
    expect(page).to have_css ".btn.btn-primary", minimum: 2
    expect(page).to have_css ".badge-highlight", text: "Champion", count: 2
    expect(page).to have_css ".bracket-entrant.is-won", count: 10
    expect(page).to have_css ".bracket-entrant.is-lost", count: 6
    expect(page).to have_css ".action-bar", count: 2
    expect(page).to have_css ".hero .mini-bracket", count: 2
    expect(page).to have_css ".steps .step", count: 4
  end

  scenario "anyone else is turned away" do
    login_as(create(:user), scope: :user)
    visit styleguide_path

    expect(page).to have_current_path groups_path
    expect(page).to have_text "Only admins can do that."
  end
end
