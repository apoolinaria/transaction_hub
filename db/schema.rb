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

ActiveRecord::Schema[8.1].define(version: 2026_04_09_000008) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "accounts", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "currency"
    t.string "external_id", null: false
    t.string "institution"
    t.string "name", null: false
    t.jsonb "raw_payload", default: {}, null: false
    t.string "source_type", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["source_type", "external_id"], name: "index_accounts_on_source_type_and_external_id", unique: true
    t.index ["user_id"], name: "index_accounts_on_user_id"
  end

  create_table "categories", force: :cascade do |t|
    t.bigint "category_group_id", null: false
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.index ["category_group_id", "name"], name: "index_categories_on_category_group_id_and_name", unique: true
    t.index ["category_group_id"], name: "index_categories_on_category_group_id"
  end

  create_table "category_groups", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_category_groups_on_name", unique: true
  end

  create_table "duplicate_transactions", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.integer "amount_cents", null: false
    t.datetime "created_at", null: false
    t.string "description"
    t.bigint "existing_transaction_id", null: false
    t.string "external_id", null: false
    t.string "fingerprint", null: false
    t.jsonb "raw_payload", default: {}, null: false
    t.bigint "sync_run_id", null: false
    t.date "transacted_on", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id", "external_id"], name: "index_duplicate_transactions_on_account_id_and_external_id"
    t.index ["account_id"], name: "index_duplicate_transactions_on_account_id"
    t.index ["existing_transaction_id"], name: "index_duplicate_transactions_on_existing_transaction_id"
    t.index ["fingerprint"], name: "index_duplicate_transactions_on_fingerprint"
    t.index ["sync_run_id"], name: "index_duplicate_transactions_on_sync_run_id"
  end

  create_table "sync_runs", force: :cascade do |t|
    t.datetime "completed_at"
    t.datetime "created_at", null: false
    t.integer "duplicates_skipped", default: 0, null: false
    t.text "error_log"
    t.integer "malformed_count", default: 0, null: false
    t.integer "records_fetched", default: 0, null: false
    t.integer "records_inserted", default: 0, null: false
    t.integer "records_updated", default: 0, null: false
    t.datetime "started_at"
    t.string "status", default: "running", null: false
    t.datetime "updated_at", null: false
    t.index ["started_at"], name: "index_sync_runs_on_started_at"
    t.index ["status"], name: "index_sync_runs_on_status"
  end

  create_table "transactions", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.integer "amount_in_cents", null: false
    t.bigint "category_id"
    t.datetime "created_at", null: false
    t.string "description"
    t.string "external_id", null: false
    t.string "fingerprint", null: false
    t.jsonb "raw_payload", default: {}, null: false
    t.date "transacted_on", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id", "external_id"], name: "index_transactions_on_account_id_and_external_id", unique: true
    t.index ["account_id"], name: "index_transactions_on_account_id"
    t.index ["amount_in_cents"], name: "index_transactions_on_amount_in_cents"
    t.index ["category_id"], name: "index_transactions_on_category_id"
    t.index ["fingerprint"], name: "index_transactions_on_fingerprint"
    t.index ["transacted_on"], name: "index_transactions_on_transacted_on"
  end

  create_table "users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email", null: false
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
  end

  add_foreign_key "accounts", "users"
  add_foreign_key "categories", "category_groups"
  add_foreign_key "duplicate_transactions", "accounts"
  add_foreign_key "duplicate_transactions", "sync_runs"
  add_foreign_key "duplicate_transactions", "transactions", column: "existing_transaction_id"
  add_foreign_key "transactions", "accounts"
  add_foreign_key "transactions", "categories"
end
