# frozen_string_literal: true

class CreateCoreDomainTables < ActiveRecord::Migration[8.0]
  def change
    # 1. Monitors
    create_table :monitors do |t|
      t.string :name, null: false
      t.string :monitor_type, null: false, default: "http" # http, ping, port, ssl, dns, heartbeat
      t.string :url, null: false
      t.integer :check_frequency_seconds, null: false, default: 60
      t.integer :timeout_seconds, null: false, default: 10
      t.string :status, null: false, default: "up" # up, down, degraded, paused
      t.integer :expected_status_code, default: 200
      t.string :request_method, default: "GET"
      t.text :request_body
      t.json :request_headers, default: {}
      t.integer :current_response_time_ms, default: 0
      t.float :uptime_percent_90d, default: 100.0
      t.datetime :last_checked_at
      t.datetime :last_status_change_at
      t.timestamps
    end
    add_index :monitors, :status
    add_index :monitors, :last_checked_at

    # 2. Incidents
    create_table :incidents do |t|
      t.references :monitor, foreign_key: true, null: true
      t.string :title, null: false
      t.string :status, null: false, default: "investigating" # investigating, identified, monitoring, resolved
      t.string :severity, null: false, default: "major" # critical, major, minor
      t.text :root_cause
      t.datetime :started_at, null: false
      t.datetime :acknowledged_at
      t.datetime :resolved_at
      t.timestamps
    end
    add_index :incidents, :status
    add_index :incidents, :started_at

    # 3. Incident Timeline / Comments
    create_table :incident_timelines do |t|
      t.references :incident, null: false, foreign_key: true
      t.string :author_name, null: false, default: "System"
      t.string :status, null: false
      t.text :comment, null: false
      t.timestamps
    end

    # 4. On-Call Schedules & Escalation Policies
    create_table :on_call_schedules do |t|
      t.string :name, null: false
      t.string :time_zone, null: false, default: "UTC"
      t.string :rotation_type, null: false, default: "weekly" # daily, weekly, custom
      t.timestamps
    end

    create_table :escalation_policies do |t|
      t.string :name, null: false
      t.integer :escalate_after_minutes, default: 5
      t.timestamps
    end

    # 5. Status Pages & Components
    create_table :status_pages do |t|
      t.string :name, null: false
      t.string :subdomain, null: false
      t.string :custom_domain
      t.string :headline, default: "All Systems Operational"
      t.boolean :is_public, default: true
      t.timestamps
    end
    add_index :status_pages, :subdomain, unique: true

    create_table :status_page_components do |t|
      t.references :status_page, null: false, foreign_key: true
      t.references :monitor, foreign_key: true, null: true
      t.string :name, null: false
      t.string :status, null: false, default: "operational" # operational, degraded, partial_outage, major_outage
      t.integer :position, default: 0
      t.timestamps
    end
  end
end
