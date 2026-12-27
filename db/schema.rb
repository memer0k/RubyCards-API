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

ActiveRecord::Schema[8.1].define(version: 2026_12_27_171148) do
  create_table "cards", force: :cascade do |t|
    t.integer "topic_id", null: false
    t.text "question", null: false
    t.text "explanation", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.json "options", null: false
    t.json "correct_options", null: false
    t.index ["topic_id", "question"], name: "index_cards_on_topic_id_and_question", unique: true
    t.index ["topic_id"], name: "index_cards_on_topic_id"
  end

  create_table "favorites", force: :cascade do |t|
    t.integer "user_id", null: false
    t.integer "card_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["card_id"], name: "index_favorites_on_card_id"
    t.index ["user_id", "card_id"], name: "index_favorites_on_user_id_and_card_id", unique: true
    t.index ["user_id"], name: "index_favorites_on_user_id"
  end

  create_table "personal_cards", force: :cascade do |t|
    t.integer "user_id", null: false
    t.text "question", null: false
    t.json "options", null: false
    t.json "correct_options", null: false
    t.text "explanation", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_personal_cards_on_user_id"
  end

  create_table "study_results", force: :cascade do |t|
    t.integer "user_id", null: false
    t.integer "card_id", null: false
    t.boolean "correct", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.json "selected_options", null: false
    t.index ["card_id"], name: "index_study_results_on_card_id"
    t.index ["user_id"], name: "index_study_results_on_user_id"
  end

  create_table "topics", force: :cascade do |t|
    t.string "name", null: false
    t.text "description", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_topics_on_name", unique: true
  end

  create_table "users", force: :cascade do |t|
    t.string "name"
    t.string "email"
    t.string "password_digest"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "auth_token"
  end

  add_foreign_key "cards", "topics"
  add_foreign_key "favorites", "cards"
  add_foreign_key "favorites", "users"
  add_foreign_key "personal_cards", "users"
  add_foreign_key "study_results", "cards"
  add_foreign_key "study_results", "users"
end
