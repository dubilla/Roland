# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_12_05_000000) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "api_tokens", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "name", null: false
    t.string "token_digest", null: false
    t.datetime "last_used_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["token_digest"], name: "index_api_tokens_on_token_digest", unique: true
    t.index ["user_id"], name: "index_api_tokens_on_user_id"
  end

  create_table "entrants", id: :serial, force: :cascade do |t|
    t.integer "player_id"
    t.integer "tournament_id"
    t.string "name"
    t.integer "seed"
    t.index ["player_id"], name: "index_entrants_on_player_id"
    t.index ["tournament_id"], name: "index_entrants_on_tournament_id"
  end

  create_table "entries", id: :serial, force: :cascade do |t|
    t.integer "group_tournament_id", null: false
    t.integer "user_id", null: false
    t.string "name"
    t.index ["group_tournament_id"], name: "index_entries_on_group_tournament_id"
    t.index ["user_id"], name: "index_entries_on_user_id"
  end

  create_table "group_memberships", id: :serial, force: :cascade do |t|
    t.integer "group_id", null: false
    t.integer "user_id", null: false
    t.index ["group_id", "user_id"], name: "index_group_memberships_on_group_id_and_user_id"
    t.index ["group_id"], name: "index_group_memberships_on_group_id"
    t.index ["user_id", "group_id"], name: "index_group_memberships_on_user_id_and_group_id"
    t.index ["user_id"], name: "index_group_memberships_on_user_id"
  end

  create_table "group_tournaments", id: :serial, force: :cascade do |t|
    t.integer "group_id", null: false
    t.integer "tournament_id"
    t.index ["group_id"], name: "index_group_tournaments_on_group_id"
    t.index ["tournament_id"], name: "index_group_tournaments_on_tournament_id"
  end

  create_table "groups", id: :serial, force: :cascade do |t|
    t.string "name"
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
  end

  create_table "matchups", id: :serial, force: :cascade do |t|
    t.integer "tournament_id"
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
    t.integer "slot_id", null: false
    t.integer "external_id"
    t.index ["slot_id"], name: "index_matchups_on_slot_id"
  end

  create_table "opponents", id: :serial, force: :cascade do |t|
    t.integer "matchup_id", null: false
    t.integer "entrant_id", null: false
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
    t.boolean "winner"
    t.index ["entrant_id"], name: "index_opponents_on_entrant_id"
    t.index ["matchup_id"], name: "index_opponents_on_matchup_id"
  end

  create_table "picks", id: :serial, force: :cascade do |t|
    t.integer "entry_id"
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
    t.integer "slot_id"
    t.integer "entrant_id"
    t.boolean "winner"
    t.index ["entrant_id"], name: "index_picks_on_entrant_id"
    t.index ["slot_id"], name: "index_picks_on_slot_id"
  end

  create_table "players", id: :serial, force: :cascade do |t|
    t.string "first_name"
    t.string "last_name"
    t.integer "external_id", null: false
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
  end

  create_table "slots", id: :serial, force: :cascade do |t|
    t.integer "tournament_id"
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
    t.string "name"
    t.string "ancestry"
    t.index ["ancestry"], name: "index_slots_on_ancestry"
  end

  create_table "tournaments", id: :serial, force: :cascade do |t|
    t.string "name"
    t.datetime "starts_at", precision: nil
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.boolean "locked"
  end

  create_table "users", id: :serial, force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at", precision: nil
    t.datetime "remember_created_at", precision: nil
    t.integer "sign_in_count", default: 0, null: false
    t.datetime "current_sign_in_at", precision: nil
    t.datetime "last_sign_in_at", precision: nil
    t.inet "current_sign_in_ip"
    t.inet "last_sign_in_ip"
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.boolean "admin"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "api_tokens", "users"
  add_foreign_key "entrants", "players"
  add_foreign_key "entrants", "tournaments"
  add_foreign_key "entries", "group_tournaments"
  add_foreign_key "entries", "users"
  add_foreign_key "group_memberships", "groups"
  add_foreign_key "group_memberships", "users"
  add_foreign_key "group_tournaments", "groups"
  add_foreign_key "group_tournaments", "tournaments"
  add_foreign_key "picks", "entrants"
  add_foreign_key "picks", "slots"
end
