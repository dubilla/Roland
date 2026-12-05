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
end
