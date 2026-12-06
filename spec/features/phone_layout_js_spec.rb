require "rails_helper"

RSpec.feature "Phone layout", type: :feature, js: true do
  let(:user) { create :user, email: "a.rather.long.address.for.a.phone@example.com" }
  let(:rival) { create :user, email: "rival@example.com" }
  let(:tournament) { create :tournament, name: "Australian Open 2027 Men's Singles", starts_at: 1.day.from_now }
  let(:group_tournament) { create :group_tournament, group: create(:group, name: "Sunday Morning Hitters"), tournament: tournament }
  let!(:mine) { create :entry, name: "Serve and volley forever", user: user, group_tournament: group_tournament }
  let!(:theirs) { create :entry, name: "Their Bracket", user: rival, group_tournament: group_tournament }

  before do
    names = ["1 Jannik Sinner", "Qualifier", "Learner Tien", "8 Holger Rune", "5 Jack Draper", "Joao Fonseca", "Alex de Minaur", "2 Carlos Alcaraz"]
    Draw.new(tournament: tournament, entrants: names.join("\n")).save
    login_as(user, scope: :user)
  end

  def expect_no_sideways_scroll
    widths = page.evaluate_script("[document.documentElement.scrollWidth, document.documentElement.clientWidth]")
    expect(widths[0]).to be <= widths[1]
    overflowing = page.evaluate_script("[...document.querySelectorAll('.table-wrap')].filter(el => el.scrollWidth > el.clientWidth).length")
    expect(overflowing).to eq 0
  end

  scenario "the bracket being picked fits the screen" do
    visit entry_path(mine)

    expect(page).to have_button "Save picks"
    expect_no_sideways_scroll
  end

  scenario "the brackets in a pool fit the screen before picks lock" do
    visit group_tournament_path(group_tournament)

    expect(page).to have_css "[aria-label=Brackets]"
    expect_no_sideways_scroll
  end

  scenario "the standings and a locked bracket fit the screen" do
    tournament.update!(starts_at: 1.minute.ago)

    visit group_tournament_path(group_tournament)
    expect(page).to have_css "[aria-label=Standings]"
    expect_no_sideways_scroll

    click_link "Their Bracket"
    expect(page).to have_css "h1", text: "Their Bracket"
    expect_no_sideways_scroll
  end

  scenario "the header stays on one row at the narrowest phone width for an admin" do
    user.update!(admin: true)
    page.current_window.resize_to(320, 640)

    visit groups_path
    header_height = page.evaluate_script("document.querySelector('.site-header-inner').getBoundingClientRect().height")
    expect(header_height).to be < 80
    expect_no_sideways_scroll
  ensure
    page.current_window.resize_to(390, 844)
  end

  scenario "scrolling up from the top of the bracket brings back the header" do
    big = create :tournament, name: "Roland Garros 2027", starts_at: 1.day.from_now
    Draw.new(tournament: big, entrants: (1..32).map { |seed| "Player #{seed}" }.join("\n")).save
    entry = create :entry, user: user, group_tournament: create(:group_tournament, group: group_tournament.group, tournament: big)

    visit entry_path(entry)
    page.execute_script("window.scrollTo(0, document.querySelector('.bracket').getBoundingClientRect().top + window.scrollY)")
    expect(page.evaluate_script("window.scrollY")).to be > 0

    page.driver.browser.page.command("Input.dispatchMouseEvent", type: "mouseWheel", x: 150, y: 400, deltaX: 0, deltaY: -2000)

    scrolled = 20.times.map { sleep 0.05; page.evaluate_script("window.scrollY") }.last
    expect(scrolled).to eq 0
  end
end
