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

ActiveRecord::Schema[8.0].define(version: 2027_01_01_135954) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "active_storage_attachments", force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.string "service_name", null: false
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.datetime "created_at", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "authentications", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "provider", null: false
    t.string "uid", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["provider", "uid"], name: "index_authentications_on_provider_and_uid"
  end

  create_table "chat_messages", force: :cascade do |t|
    t.bigint "chat_room_id", null: false
    t.bigint "user_id", null: false
    t.text "content"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["chat_room_id"], name: "index_chat_messages_on_chat_room_id"
    t.index ["user_id"], name: "index_chat_messages_on_user_id"
  end

  create_table "chat_room_users", force: :cascade do |t|
    t.bigint "chat_room_id", null: false
    t.bigint "user_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["chat_room_id", "user_id"], name: "index_chat_room_users_on_chat_room_id_and_user_id", unique: true
    t.index ["chat_room_id"], name: "index_chat_room_users_on_chat_room_id"
    t.index ["user_id"], name: "index_chat_room_users_on_user_id"
  end

  create_table "chat_rooms", force: :cascade do |t|
    t.bigint "practice_match_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "team_id"
    t.index ["practice_match_id"], name: "index_chat_rooms_on_practice_match_id"
    t.index ["team_id"], name: "index_chat_rooms_on_team_id", unique: true
  end

  create_table "city_tags", force: :cascade do |t|
    t.string "name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "diaries", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.date "practiced_on", null: false
    t.integer "kind", default: 0, null: false
    t.text "content", null: false
    t.text "reflection"
    t.text "next_action"
    t.boolean "is_public", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "team_id"
    t.index ["is_public", "practiced_on"], name: "index_diaries_on_is_public_and_practiced_on"
    t.index ["team_id"], name: "index_diaries_on_team_id"
    t.index ["user_id"], name: "index_diaries_on_user_id"
  end

  create_table "diary_likes", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "diary_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["diary_id"], name: "index_diary_likes_on_diary_id"
    t.index ["user_id", "diary_id"], name: "index_diary_likes_on_user_id_and_diary_id", unique: true
    t.index ["user_id"], name: "index_diary_likes_on_user_id"
  end

  create_table "friendships", force: :cascade do |t|
    t.bigint "requester_id", null: false
    t.bigint "addressee_id", null: false
    t.integer "status", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["addressee_id"], name: "index_friendships_on_addressee_id"
    t.index ["requester_id", "addressee_id"], name: "index_friendships_on_requester_id_and_addressee_id", unique: true
    t.index ["requester_id"], name: "index_friendships_on_requester_id"
  end

  create_table "genre_generation_tags", force: :cascade do |t|
    t.string "name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "goals", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.integer "kind", default: 0, null: false
    t.string "title", null: false
    t.date "target_month"
    t.boolean "achieved", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_goals_on_user_id"
  end

  create_table "likes", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "practice_match_id", null: false
    t.integer "like_status"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "liked_user_id"
    t.index ["liked_user_id"], name: "index_likes_on_liked_user_id"
    t.index ["practice_match_id"], name: "index_likes_on_practice_match_id"
    t.index ["user_id"], name: "index_likes_on_user_id"
  end

  create_table "notifications", force: :cascade do |t|
    t.bigint "visitor_id", null: false
    t.bigint "visited_id", null: false
    t.bigint "practice_match_id"
    t.string "action"
    t.boolean "checked", default: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "diary_id"
    t.bigint "team_id"
    t.bigint "team_event_id"
    t.bigint "team_announcement_id"
    t.index ["diary_id"], name: "index_notifications_on_diary_id"
    t.index ["practice_match_id"], name: "index_notifications_on_practice_match_id"
    t.index ["team_announcement_id"], name: "index_notifications_on_team_announcement_id"
    t.index ["team_event_id"], name: "index_notifications_on_team_event_id"
    t.index ["team_id"], name: "index_notifications_on_team_id"
    t.index ["visited_id", "checked"], name: "index_notifications_on_visited_id_and_checked"
    t.index ["visited_id"], name: "index_notifications_on_visited_id"
    t.index ["visitor_id"], name: "index_notifications_on_visitor_id"
  end

  create_table "practice_matches", force: :cascade do |t|
    t.date "schedule"
    t.text "place"
    t.text "remarks"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id"
    t.string "address"
    t.float "latitude"
    t.float "longitude"
    t.bigint "team_id"
    t.index ["team_id"], name: "index_practice_matches_on_team_id"
    t.index ["user_id"], name: "index_practice_matches_on_user_id"
  end

  create_table "practice_matches_cities", force: :cascade do |t|
    t.bigint "practice_match_id", null: false
    t.bigint "city_tag_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["city_tag_id"], name: "index_practice_matches_cities_on_city_tag_id"
    t.index ["practice_match_id"], name: "index_practice_matches_cities_on_practice_match_id"
  end

  create_table "practice_matches_prefectures", force: :cascade do |t|
    t.bigint "practice_match_id", null: false
    t.bigint "prefecture_tag_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["practice_match_id"], name: "index_practice_matches_prefectures_on_practice_match_id"
    t.index ["prefecture_tag_id"], name: "index_practice_matches_prefectures_on_prefecture_tag_id"
  end

  create_table "prefecture_tags", force: :cascade do |t|
    t.string "name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "profile_genre_generations", force: :cascade do |t|
    t.integer "profile_id", null: false
    t.integer "genre_generation_tag_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "profile_sports", force: :cascade do |t|
    t.integer "profile_id"
    t.integer "sports_tag_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "profiles", force: :cascade do |t|
    t.integer "user_id"
    t.string "name"
    t.string "location"
    t.text "introduction"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "avatar"
    t.boolean "is_locked", default: false, null: false
  end

  create_table "reposts", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "diary_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["diary_id"], name: "index_reposts_on_diary_id"
    t.index ["user_id", "diary_id"], name: "index_reposts_on_user_id_and_diary_id", unique: true
    t.index ["user_id"], name: "index_reposts_on_user_id"
  end

  create_table "sports_tags", force: :cascade do |t|
    t.string "name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "team_announcements", force: :cascade do |t|
    t.bigint "team_id", null: false
    t.bigint "user_id", null: false
    t.string "title", null: false
    t.text "body"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "team_event_id"
    t.index ["team_event_id"], name: "index_team_announcements_on_team_event_id"
    t.index ["team_id"], name: "index_team_announcements_on_team_id"
    t.index ["user_id"], name: "index_team_announcements_on_user_id"
  end

  create_table "team_event_attendances", force: :cascade do |t|
    t.bigint "team_event_id", null: false
    t.bigint "user_id", null: false
    t.integer "status", default: 0, null: false
    t.string "comment"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["team_event_id", "user_id"], name: "index_team_event_attendances_on_team_event_id_and_user_id", unique: true
    t.index ["team_event_id"], name: "index_team_event_attendances_on_team_event_id"
    t.index ["user_id"], name: "index_team_event_attendances_on_user_id"
  end

  create_table "team_event_reviews", force: :cascade do |t|
    t.bigint "team_event_id", null: false
    t.bigint "user_id", null: false
    t.text "content", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["team_event_id"], name: "index_team_event_reviews_on_team_event_id"
    t.index ["user_id"], name: "index_team_event_reviews_on_user_id"
  end

  create_table "team_events", force: :cascade do |t|
    t.bigint "team_id", null: false
    t.bigint "user_id", null: false
    t.bigint "practice_match_id"
    t.integer "kind", default: 0, null: false
    t.string "title", null: false
    t.date "starts_on", null: false
    t.time "start_time"
    t.string "place"
    t.text "note"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["practice_match_id"], name: "index_team_events_on_practice_match_id"
    t.index ["team_id", "starts_on"], name: "index_team_events_on_team_id_and_starts_on"
    t.index ["team_id"], name: "index_team_events_on_team_id"
    t.index ["user_id"], name: "index_team_events_on_user_id"
  end

  create_table "team_memberships", force: :cascade do |t|
    t.bigint "team_id", null: false
    t.bigint "user_id", null: false
    t.integer "role", default: 0, null: false
    t.integer "status", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "events_seen_at", default: -> { "CURRENT_TIMESTAMP" }, null: false
    t.datetime "announcements_seen_at", default: -> { "CURRENT_TIMESTAMP" }, null: false
    t.index ["team_id", "user_id"], name: "index_team_memberships_on_team_id_and_user_id", unique: true
    t.index ["team_id"], name: "index_team_memberships_on_team_id"
    t.index ["user_id"], name: "index_team_memberships_on_user_id"
  end

  create_table "teams", force: :cascade do |t|
    t.string "name", null: false
    t.string "sport"
    t.string "location"
    t.text "introduction"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "user_practice_matches", force: :cascade do |t|
    t.bigint "user_id"
    t.bigint "practice_match_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "team_id"
    t.index ["practice_match_id"], name: "index_user_practice_matches_on_practice_match_id"
    t.index ["team_id"], name: "index_user_practice_matches_on_team_id"
    t.index ["user_id"], name: "index_user_practice_matches_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", null: false
    t.string "crypted_password"
    t.string "salt"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_token_expires_at"
    t.datetime "reset_password_email_sent_at"
    t.integer "access_count_to_reset_password_page", default: 0
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token"
  end

  create_table "workout_todos", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "title", null: false
    t.date "due_on", null: false
    t.boolean "done", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_workout_todos_on_user_id"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "chat_messages", "chat_rooms"
  add_foreign_key "chat_messages", "users"
  add_foreign_key "chat_room_users", "chat_rooms"
  add_foreign_key "chat_room_users", "users"
  add_foreign_key "chat_rooms", "practice_matches"
  add_foreign_key "chat_rooms", "teams"
  add_foreign_key "diaries", "teams"
  add_foreign_key "diaries", "users"
  add_foreign_key "diary_likes", "diaries"
  add_foreign_key "diary_likes", "users"
  add_foreign_key "friendships", "users", column: "addressee_id"
  add_foreign_key "friendships", "users", column: "requester_id"
  add_foreign_key "goals", "users"
  add_foreign_key "likes", "practice_matches"
  add_foreign_key "likes", "users"
  add_foreign_key "likes", "users", column: "liked_user_id"
  add_foreign_key "notifications", "diaries"
  add_foreign_key "notifications", "practice_matches"
  add_foreign_key "notifications", "team_announcements"
  add_foreign_key "notifications", "team_events"
  add_foreign_key "notifications", "teams"
  add_foreign_key "notifications", "users", column: "visited_id"
  add_foreign_key "notifications", "users", column: "visitor_id"
  add_foreign_key "practice_matches", "teams"
  add_foreign_key "practice_matches", "users"
  add_foreign_key "practice_matches_cities", "city_tags"
  add_foreign_key "practice_matches_cities", "practice_matches"
  add_foreign_key "practice_matches_prefectures", "practice_matches"
  add_foreign_key "practice_matches_prefectures", "prefecture_tags"
  add_foreign_key "profile_genre_generations", "genre_generation_tags"
  add_foreign_key "profile_genre_generations", "profiles"
  add_foreign_key "profile_sports", "profiles"
  add_foreign_key "profile_sports", "sports_tags"
  add_foreign_key "reposts", "diaries"
  add_foreign_key "reposts", "users"
  add_foreign_key "team_announcements", "team_events", on_delete: :nullify
  add_foreign_key "team_announcements", "teams"
  add_foreign_key "team_announcements", "users"
  add_foreign_key "team_event_attendances", "team_events"
  add_foreign_key "team_event_attendances", "users"
  add_foreign_key "team_event_reviews", "team_events"
  add_foreign_key "team_event_reviews", "users"
  add_foreign_key "team_events", "practice_matches"
  add_foreign_key "team_events", "teams"
  add_foreign_key "team_events", "users"
  add_foreign_key "team_memberships", "teams"
  add_foreign_key "team_memberships", "users"
  add_foreign_key "user_practice_matches", "practice_matches"
  add_foreign_key "user_practice_matches", "teams"
  add_foreign_key "user_practice_matches", "users"
  add_foreign_key "workout_todos", "users"
end
