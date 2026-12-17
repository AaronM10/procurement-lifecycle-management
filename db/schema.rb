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

ActiveRecord::Schema[8.0].define(version: 2026_05_12_090000) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  # Custom types defined in this database.
  # Note that some types may not work with other database engines. Be careful if changing database.
  create_enum "procurement_route", ["FullTender", "DirectAward", "FurtherCompetition", "APJ", "RFQ", "SupplierLists"]
  create_enum "requirement", ["Goods", "Services", "GoodsAndServices"]
  create_enum "role", ["Admin", "Procurement", "Requester", "Restricted"]
  create_enum "status_requests", ["Recieved", "TriageStarted", "AwaitingAgreement", "AwaitingVendor", "CreatingContract", "Complete"]
  create_enum "vendor_category", ["IT", "Facilities&Estates", "ResearchEquipment", "CateringEvents", "Training&Education"]

  create_table "agreements", force: :cascade do |t|
    t.integer "request_id"
    t.enum "procurement_route", enum_type: "procurement_route"
    t.datetime "timeline_start"
    t.datetime "timeline_end"
    t.integer "budget"
    t.string "risks"
    t.boolean "approved_by_requester"
    t.datetime "date_agreed"
  end

  create_table "contracts", force: :cascade do |t|
    t.integer "request_id"
    t.integer "vendor_id"
    t.string "title"
    t.string "description"
    t.integer "cost"
    t.integer "tier"
    t.datetime "start_date"
    t.datetime "end_date"
    t.string "social_and_sustianability"
    t.boolean "signed"
    t.datetime "signing_date"
    t.datetime "date_last_checked"
  end

  create_table "delayed_jobs", force: :cascade do |t|
    t.integer "priority", default: 0, null: false
    t.integer "attempts", default: 0, null: false
    t.text "handler", null: false
    t.text "last_error"
    t.datetime "run_at"
    t.datetime "locked_at"
    t.datetime "failed_at"
    t.string "locked_by"
    t.string "queue"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.index ["priority", "run_at"], name: "delayed_jobs_priority"
  end

  create_table "requests", force: :cascade do |t|
    t.integer "requester_id"
    t.integer "procurement_team_id"
    t.string "department_name"
    t.integer "budget_value"
    t.string "cost_code"
    t.boolean "budget_approved"
    t.integer "estimated_procurement_value"
    t.enum "requirement_type", default: "Goods", enum_type: "requirement"
    t.string "title"
    t.string "known_providers"
    t.datetime "date_required_by"
    t.boolean "is_renewal"
    t.integer "previous_tier"
    t.string "social_value_and_sustainability"
    t.string "key_information"
    t.datetime "date_submitted"
    t.enum "status", enum_type: "status_requests"
    t.datetime "date_completed"
  end

  create_table "sessions", force: :cascade do |t|
    t.string "session_id", null: false
    t.text "data"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["session_id"], name: "index_sessions_on_session_id", unique: true
    t.index ["updated_at"], name: "index_sessions_on_updated_at"
  end

  create_table "triages", force: :cascade do |t|
    t.integer "request_id"
    t.integer "risk_tier"
    t.enum "procurement_route", enum_type: "procurement_route"
    t.string "risk_reason"
    t.boolean "buy"
    t.string "buy_not_buy_reason"
    t.datetime "date_started"
    t.datetime "date_completed"
  end

  create_table "users", force: :cascade do |t|
    t.string "forename"
    t.string "surname"
    t.string "email", default: "", null: false
    t.enum "role", default: "Requester", null: false, enum_type: "role"
    t.string "encrypted_password", default: "", null: false
    t.datetime "remember_created_at"
    t.integer "sign_in_count", default: 0, null: false
    t.datetime "current_sign_in_at"
    t.datetime "last_sign_in_at"
    t.string "current_sign_in_ip"
    t.string "last_sign_in_ip"
    t.string "username"
    t.string "account_type"
    t.string "uid"
    t.string "mail"
    t.string "ou"
    t.string "givenname"
    t.string "sn"
    t.index "lower((email)::text)", name: "index_users_on_lower_email", unique: true, where: "((email)::text <> ''::text)"
    t.index ["uid"], name: "index_users_on_uid", unique: true, where: "((uid IS NOT NULL) AND ((uid)::text <> ''::text))"
    t.index ["username"], name: "index_users_on_username", unique: true, where: "((username IS NOT NULL) AND ((username)::text <> ''::text))"
  end

  create_table "vendors", force: :cascade do |t|
    t.string "name"
    t.string "description"
    t.enum "category", enum_type: "vendor_category"
    t.string "phone_number"
    t.string "email"
    t.string "address"
  end
end
