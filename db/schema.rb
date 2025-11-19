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

ActiveRecord::Schema[8.1].define(version: 2025_11_15_154831) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "categories", force: :cascade do |t|
    t.integer "companies_count"
    t.datetime "created_at", null: false
    t.text "description"
    t.string "google_maps_category"
    t.string "name"
    t.string "slug"
    t.datetime "updated_at", null: false
    t.index ["slug"], name: "index_categories_on_slug", unique: true
  end

  create_table "companies", force: :cascade do |t|
    t.text "address"
    t.string "category"
    t.string "city"
    t.string "country"
    t.datetime "created_at", null: false
    t.string "email"
    t.string "google_place_id"
    t.decimal "latitude"
    t.decimal "longitude"
    t.string "name"
    t.string "postal_code"
    t.decimal "rating"
    t.integer "reviews_count"
    t.datetime "scraped_at"
    t.string "state"
    t.datetime "updated_at", null: false
    t.string "website"
    t.index ["google_place_id"], name: "index_companies_on_google_place_id", unique: true
  end

  create_table "phones", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.string "country_code"
    t.datetime "created_at", null: false
    t.boolean "is_mobile"
    t.boolean "is_whatsapp"
    t.string "number"
    t.integer "phone_type"
    t.string "raw_number"
    t.datetime "updated_at", null: false
    t.datetime "whatsapp_verified_at"
    t.index ["company_id"], name: "index_phones_on_company_id"
  end

  create_table "scraping_logs", force: :cascade do |t|
    t.string "action"
    t.datetime "created_at", null: false
    t.integer "duration_ms"
    t.text "error_message"
    t.jsonb "response_data"
    t.bigint "search_id", null: false
    t.string "source"
    t.string "status"
    t.datetime "updated_at", null: false
    t.index ["search_id"], name: "index_scraping_logs_on_search_id"
  end

  create_table "searches", force: :cascade do |t|
    t.string "category"
    t.integer "companies_found"
    t.datetime "completed_at"
    t.datetime "created_at", null: false
    t.text "error_message"
    t.string "location"
    t.string "query"
    t.jsonb "search_params"
    t.datetime "started_at"
    t.integer "status"
    t.integer "total_results"
    t.datetime "updated_at", null: false
    t.integer "whatsapp_found"
  end

  add_foreign_key "phones", "companies"
  add_foreign_key "scraping_logs", "searches"
end
