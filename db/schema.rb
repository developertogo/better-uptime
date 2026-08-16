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

ActiveRecord::Schema[8.0].define(version: 2026_08_16_000000) do
  create_table "api_keys", force: :cascade do |t|
    t.integer "team_id", null: false
    t.string "name", null: false
    t.string "token_digest", null: false
    t.string "token_prefix", null: false
    t.datetime "last_used_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "deleted_at"
    t.index ["deleted_at"], name: "index_api_keys_on_deleted_at"
    t.index ["team_id"], name: "index_api_keys_on_team_id"
    t.index ["token_prefix"], name: "index_api_keys_on_token_prefix"
  end

  create_table "billing_subscriptions", force: :cascade do |t|
    t.integer "team_id", null: false
    t.string "stripe_customer_id"
    t.string "stripe_subscription_id"
    t.string "plan_name", default: "Pro"
    t.string "status", default: "active"
    t.integer "monitors_limit", default: 50
    t.integer "heartbeats_limit", default: 50
    t.integer "status_pages_limit", default: 10
    t.datetime "current_period_end", default: -> { "DATETIME('now', '+30 days')" }
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["team_id"], name: "index_billing_subscriptions_on_team_id"
  end

  create_table "cache_entries", primary_key: "key", id: :string, force: :cascade do |t|
    t.binary "value", null: false
    t.datetime "expires_at"
    t.datetime "created_at", null: false
    t.index ["expires_at"], name: "index_cache_entries_on_expires_at"
  end

  create_table "escalation_policies", force: :cascade do |t|
    t.string "name", null: false
    t.integer "escalate_after_minutes", default: 5
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "incident_timelines", force: :cascade do |t|
    t.integer "incident_id", null: false
    t.string "author_name", default: "System", null: false
    t.string "status", null: false
    t.text "comment", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["incident_id"], name: "index_incident_timelines_on_incident_id"
  end

  create_table "incidents", force: :cascade do |t|
    t.integer "monitor_id"
    t.string "title", null: false
    t.string "status", default: "investigating", null: false
    t.string "severity", default: "major", null: false
    t.text "root_cause"
    t.datetime "started_at", null: false
    t.datetime "acknowledged_at"
    t.datetime "resolved_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "deleted_at"
    t.index ["deleted_at"], name: "index_incidents_on_deleted_at"
    t.index ["monitor_id"], name: "index_incidents_on_monitor_id"
    t.index ["started_at"], name: "index_incidents_on_started_at"
    t.index ["status"], name: "index_incidents_on_status"
  end

  create_table "monitor_ping_results", force: :cascade do |t|
    t.bigint "monitor_id", null: false
    t.string "status", null: false
    t.integer "response_time_ms", null: false
    t.integer "status_code"
    t.string "ip_address"
    t.text "error_message"
    t.datetime "timestamp", null: false
    t.index ["monitor_id", "timestamp"], name: "index_monitor_ping_results_on_monitor_id_and_timestamp"
    t.index ["timestamp"], name: "index_monitor_ping_results_on_timestamp"
  end

  create_table "monitors", force: :cascade do |t|
    t.string "name", null: false
    t.string "monitor_type", default: "http", null: false
    t.string "url", null: false
    t.integer "check_frequency_seconds", default: 60, null: false
    t.integer "timeout_seconds", default: 10, null: false
    t.string "status", default: "up", null: false
    t.integer "expected_status_code", default: 200
    t.string "request_method", default: "GET"
    t.text "request_body"
    t.json "request_headers", default: {}
    t.integer "current_response_time_ms", default: 0
    t.float "uptime_percent_90d", default: 100.0
    t.datetime "last_checked_at"
    t.datetime "last_status_change_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "deleted_at"
    t.index ["deleted_at"], name: "index_monitors_on_deleted_at"
    t.index ["last_checked_at"], name: "index_monitors_on_last_checked_at"
    t.index ["status"], name: "index_monitors_on_status"
  end

  create_table "on_call_schedules", force: :cascade do |t|
    t.string "name", null: false
    t.string "time_zone", default: "UTC", null: false
    t.string "rotation_type", default: "weekly", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "deleted_at"
    t.index ["deleted_at"], name: "index_on_call_schedules_on_deleted_at"
  end

  create_table "organization_settings", force: :cascade do |t|
    t.integer "team_id", null: false
    t.string "company_name", default: "BetterUptime Inc."
    t.string "billing_email", default: "billing@betteruptime.com"
    t.string "primary_color", default: "#2563EB"
    t.string "logo_url"
    t.boolean "dark_mode_default", default: true
    t.boolean "email_alerts_enabled", default: true
    t.boolean "sms_alerts_enabled", default: true
    t.boolean "phone_alerts_enabled", default: false
    t.boolean "slack_alerts_enabled", default: false
    t.string "slack_webhook_url"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["team_id"], name: "index_organization_settings_on_team_id"
  end

  create_table "sso_configurations", force: :cascade do |t|
    t.integer "team_id", null: false
    t.boolean "enabled", default: false
    t.string "provider", default: "saml"
    t.string "idp_entity_id"
    t.string "idp_sso_url"
    t.text "idp_certificate"
    t.boolean "enforce_sso", default: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["team_id"], name: "index_sso_configurations_on_team_id"
  end

  create_table "status_page_components", force: :cascade do |t|
    t.integer "status_page_id", null: false
    t.integer "monitor_id"
    t.string "name", null: false
    t.string "status", default: "operational", null: false
    t.integer "position", default: 0
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "deleted_at"
    t.index ["deleted_at"], name: "index_status_page_components_on_deleted_at"
    t.index ["monitor_id"], name: "index_status_page_components_on_monitor_id"
    t.index ["status_page_id"], name: "index_status_page_components_on_status_page_id"
  end

  create_table "status_pages", force: :cascade do |t|
    t.string "name", null: false
    t.string "subdomain", null: false
    t.string "custom_domain"
    t.string "headline", default: "All Systems Operational"
    t.boolean "is_public", default: true
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "deleted_at"
    t.index ["deleted_at"], name: "index_status_pages_on_deleted_at"
    t.index ["subdomain"], name: "index_status_pages_on_subdomain", unique: true
  end

  create_table "team_memberships", force: :cascade do |t|
    t.integer "team_id", null: false
    t.integer "user_id", null: false
    t.string "role", default: "member"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "deleted_at"
    t.index ["deleted_at"], name: "index_team_memberships_on_deleted_at"
    t.index ["team_id"], name: "index_team_memberships_on_team_id"
    t.index ["user_id"], name: "index_team_memberships_on_user_id"
  end

  create_table "teams", force: :cascade do |t|
    t.string "name", null: false
    t.string "slug", null: false
    t.string "plan", default: "pro"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["slug"], name: "index_teams_on_slug", unique: true
  end

  create_table "telemetry_logs", force: :cascade do |t|
    t.string "service_name", null: false
    t.string "severity", null: false
    t.text "message", null: false
    t.json "attributes_json", default: {}
    t.datetime "timestamp", null: false
    t.index ["service_name", "severity", "timestamp"], name: "idx_on_service_name_severity_timestamp_31121d6a9b"
    t.index ["timestamp"], name: "index_telemetry_logs_on_timestamp"
  end

  create_table "telemetry_metrics", force: :cascade do |t|
    t.string "name", null: false
    t.float "value", null: false
    t.json "tags", default: {}
    t.datetime "timestamp", null: false
    t.index ["name", "timestamp"], name: "index_telemetry_metrics_on_name_and_timestamp"
  end

  create_table "telemetry_traces", force: :cascade do |t|
    t.string "trace_id", null: false
    t.string "span_id", null: false
    t.string "parent_span_id"
    t.string "name", null: false
    t.string "service_name", null: false
    t.float "duration_ms", null: false
    t.integer "status_code"
    t.json "attributes_json", default: {}
    t.datetime "timestamp", null: false
    t.index ["service_name", "timestamp"], name: "index_telemetry_traces_on_service_name_and_timestamp"
    t.index ["trace_id", "span_id"], name: "index_telemetry_traces_on_trace_id_and_span_id"
  end

  create_table "users", force: :cascade do |t|
    t.integer "team_id", null: false
    t.string "email", null: false
    t.string "password_digest", null: false
    t.string "first_name", null: false
    t.string "last_name", null: false
    t.string "role", default: "member", null: false
    t.string "time_zone", default: "UTC"
    t.string "phone_number"
    t.string "totp_secret"
    t.boolean "totp_enabled", default: false
    t.datetime "last_sign_in_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["team_id"], name: "index_users_on_team_id"
  end

  add_foreign_key "api_keys", "teams"
  add_foreign_key "billing_subscriptions", "teams"
  add_foreign_key "incident_timelines", "incidents"
  add_foreign_key "incidents", "monitors"
  add_foreign_key "organization_settings", "teams"
  add_foreign_key "sso_configurations", "teams"
  add_foreign_key "status_page_components", "monitors"
  add_foreign_key "status_page_components", "status_pages"
  add_foreign_key "team_memberships", "teams"
  add_foreign_key "team_memberships", "users"
  add_foreign_key "users", "teams"
end
