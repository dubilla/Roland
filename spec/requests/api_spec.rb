require "rails_helper"

RSpec.describe "Admin API", type: :request do
  let(:admin) { create :admin }
  let(:token) { admin.api_tokens.create!(name: "laptop") }
  let(:headers) { { "Authorization" => "Bearer #{token.plaintext}", "Accept" => "application/json" } }
  let(:four) { "1 Ana\nBea\nCy\n2 Dee" }

  def json
    JSON.parse(response.body)
  end

  it "refuses requests without a valid token" do
    get "/api/tournaments"
    expect(response).to have_http_status(:unauthorized)
    expect(response.headers["WWW-Authenticate"]).to be_present

    get "/api/tournaments", headers: { "Authorization" => "Bearer nope" }
    expect(response).to have_http_status(:unauthorized)
    expect(JSON.parse(response.body)["errors"]).to be_present
  end

  it "refuses tokens that belong to non-admins" do
    user = create :user, email: "player@example.com"
    plaintext = user.api_tokens.create!(name: "phone").plaintext
    get "/api/tournaments", headers: { "Authorization" => "Bearer #{plaintext}" }
    expect(response).to have_http_status(:forbidden)
  end

  it "creates a tournament, pastes in its draw and shows the bracket" do
    post "/api/tournaments", params: { tournament: { name: "Small Open", starts_at: "2027-01-16 19:00" } }, headers: headers, as: :json
    expect(response).to have_http_status(:created)
    expect(json).to include("name" => "Small Open", "starts_at" => "2027-01-16T19:00:00-05:00", "locked" => false, "draw_size" => 0)
    id = json["id"]
    expect(token.reload.last_used_at).to be_present

    post "/api/tournaments/#{id}/draw", params: { entrants: four }, headers: headers, as: :json
    expect(response).to have_http_status(:created)
    expect(json).to include("draw_size" => 4, "seeded" => 2)
    expect(json["rounds"].map { |round| round["name"] }).to eq ["Semifinals", "Final"]
    expect(json["rounds"].first["matchups"].map { |m| m["opponents"].map { |o| o["name"] } }).to eq [["(1) Ana", "Bea"], ["Cy", "(2) Dee"]]

    get "/api/tournaments", headers: headers
    expect(json["tournaments"].map { |t| [t["name"], t["draw_size"]] }).to eq [["Small Open", 4]]
  end

  it "explains why a draw is rejected" do
    tournament = create :tournament
    post "/api/tournaments/#{tournament.id}/draw", params: { entrants: "Only\nThree\nLines" }, headers: headers, as: :json
    expect(response).to have_http_status(:unprocessable_content)
    expect(json["errors"]).to eq ["A draw needs 2, 4, 8, 16, 32, 64 or 128 entrants, one per line. This one has 3."]
  end

  it "updates a tournament" do
    tournament = create :tournament
    patch "/api/tournaments/#{tournament.id}", params: { tournament: { locked: true } }, headers: headers, as: :json
    expect(response).to have_http_status(:ok)
    expect(json["locked"]).to be true
  end

  it "deletes a draw before anyone has an entry, and refuses once someone does" do
    tournament = create :tournament
    Draw.new(tournament: tournament, entrants: four).save

    delete "/api/tournaments/#{tournament.id}/draw", headers: headers
    expect(response).to have_http_status(:ok)
    expect(json).to include("draw_size" => 0, "rounds" => [])
    expect(tournament.slots.count).to eq 0
    expect(Entrant.where(tournament_id: [tournament.id, nil]).count).to eq 0

    Draw.new(tournament: tournament.reload, entrants: four).save
    entry = create :entry, name: "Mine", user: admin, group_tournament: create(:group_tournament, group: create(:group), tournament: tournament)
    tournament.slots.each { |slot| entry.picks.create!(slot: slot) }
    delete "/api/tournaments/#{tournament.id}/draw", headers: headers
    expect(response).to have_http_status(:unprocessable_content)
    expect(tournament.slots.count).to eq 3
    expect(entry.picks.count).to eq 3
  end

  it "refuses an update with nothing it can change, or a malformed body" do
    tournament = create :tournament
    patch "/api/tournaments/#{tournament.id}", params: { tournament: { start_at: "2027-01-01" } }, headers: headers, as: :json
    expect(response).to have_http_status(:unprocessable_content)

    expect(JSON.parse(response.body)["errors"]).to eq ["Nothing to change. Send name, starts_at or locked."]

    patch "/api/tournaments/#{tournament.id}", params: { tournament: "x" }, headers: headers, as: :json
    expect(response).to have_http_status(:unprocessable_content)
  end

  it "returns 404 for a missing tournament" do
    get "/api/tournaments/0", headers: headers
    expect(response).to have_http_status(:not_found)
  end

  describe "marking results" do
    let(:tournament) { create :tournament, starts_at: 1.day.ago }
    let(:semis) { tournament.slots.where(name: "Semifinals").order(:id) }
    let(:entrants) { tournament.entrants.index_by(&:name) }

    before { Draw.new(tournament: tournament, entrants: four).save }

    def mark(matchup, winner)
      patch "/api/matchups/#{matchup.id}", params: { matchup: { winner: winner } }, headers: headers, as: :json
    end

    it "marks a winner by name, seeded name or entrant id and moves them into the next round" do
      mark semis[0].matchup, "ana"
      expect(response).to have_http_status(:ok)
      expect(json).to include("round" => "Semifinals", "id" => semis[0].matchup.id)
      expect(json["opponents"].map { |o| [o["name"], o["winner"]] }).to eq [["(1) Ana", true], ["Bea", false]]

      mark semis[1].matchup, "(2) Dee"
      expect(json["opponents"].map { |o| o["winner"] }).to eq [false, true]

      final = tournament.slots.find_by!(name: "Final").matchup
      mark final, entrants["Dee"].id.to_s
      expect(json).to include("round" => "Final")
      expect(final.reload.winner.entrant.name).to eq "Dee"
    end

    it "clears a result with a blank winner" do
      mark semis[0].matchup, "Bea"
      mark semis[0].matchup, ""
      expect(response).to have_http_status(:ok)
      expect(semis[0].matchup.reload.winner).to be_nil
      expect(tournament.slots.find_by!(name: "Final").matchup).to be_nil
    end

    it "takes a correction's winner back out of later rounds" do
      mark semis[0].matchup, "Ana"
      mark semis[1].matchup, "Dee"
      mark tournament.slots.find_by!(name: "Final").matchup, "Ana"

      mark semis[0].matchup, "Bea"
      expect(response).to have_http_status(:ok)
      final = tournament.slots.find_by!(name: "Final").matchup
      expect(final.entrants.map(&:name)).to eq ["Bea", "Dee"]
      expect(final.winner).to be_nil
    end

    it "leaves the result alone when the winner is missing or malformed" do
      mark semis[0].matchup, "Bea"
      [{ matchup: { winner_id: entrants["Ana"].id } }, { matchup: { winner: nil } }, { matchup: "x" }].each do |params|
        patch "/api/matchups/#{semis[0].matchup.id}", params: params, headers: headers, as: :json
        expect(response).to have_http_status(:bad_request)
      end
      expect(semis[0].matchup.reload.winner.entrant.name).to eq "Bea"
    end

    it "asks for an entrant id when a name matches both players" do
      Entrant.where(id: entrants["Bea"].id).update_all(name: "Ana")
      mark semis[0].matchup, "Ana"
      expect(response).to have_http_status(:unprocessable_content)
      expect(json["errors"]).to eq ["More than one player in this match is called Ana. Send (1) Ana or Ana, or an entrant id."]
    end

    it "explains a winner who isn't in the match" do
      mark semis[0].matchup, "Cy"
      expect(response).to have_http_status(:unprocessable_content)
      expect(json["errors"]).to eq ["Cy isn't in this match. Send (1) Ana or Bea, or an entrant id."]
    end

    it "refuses results before picks lock" do
      tournament.update!(starts_at: 1.day.from_now)
      mark semis[0].matchup, "Bea"
      expect(response).to have_http_status(:unprocessable_content)
      expect(json["errors"]).to eq ["Winner can't be marked until picks lock"]
    end
  end

  it "lists brackets with their pick counts and shows one round by round" do
    tournament = create :tournament, starts_at: 1.day.from_now
    Draw.new(tournament: tournament, entrants: four).save
    group_tournament = create :group_tournament, group: create(:group, name: "Hitters"), tournament: tournament
    owner = create :user, email: "owner@example.com"
    entry = create :entry, name: "Chalk", user: owner, group_tournament: group_tournament
    semis = Bracket.new(tournament.reload).rounds.first.slots
    ana = tournament.entrants.find_by(name: "Ana")
    entry.assign_picks(semis.first.id => ana.id)
    other = create :entry, name: "Elsewhere", user: owner, group_tournament: create(:group_tournament, group: create(:group), tournament: create(:tournament))

    get "/api/entries", params: { tournament_id: tournament.id }, headers: headers
    expect(response).to have_http_status(:ok)
    expect(json["entries"]).to eq [{ "id" => entry.id, "name" => "Chalk", "owner" => "owner@example.com", "pool" => "Hitters",
                                     "tournament_id" => tournament.id, "picks_made" => 1, "picks_total" => 3, "complete" => false }]

    get "/api/entries", headers: headers
    expect(json["entries"].map { |e| e["id"] }).to eq [entry.id, other.id]

    get "/api/entries/#{entry.id}", headers: headers
    expect(json["rounds"].map { |round| round["name"] }).to eq ["Semifinals", "Final"]
    expect(json["rounds"].map { |round| round["picks"].map { |pick| pick["winner"] } }).to eq [["(1) Ana", nil], [nil]]
  end
end
