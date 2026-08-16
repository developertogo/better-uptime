# frozen_string_literal: true

class CreateOtelTelemetrySchema < ActiveRecord::Migration[8.0]
  def change
    # 1. OpenTelemetry Spans & Distributed Traces
    create_table :otel_spans do |t|
      t.references :team, null: true, foreign_key: true
      t.string :trace_id, null: false, index: true
      t.string :span_id, null: false, index: true
      t.string :parent_span_id, index: true
      t.string :name, null: false
      t.string :kind, default: "INTERNAL"
      t.string :service_name, default: "unknown_service", index: true
      t.datetime :start_time, null: false, index: true
      t.datetime :end_time, null: false
      t.integer :duration_ms, default: 0
      t.string :status_code, default: "UNSET"
      t.string :status_message
      t.json :attributes_json, default: {}
      t.json :events_json, default: []
      t.json :resource_attributes, default: {}
      t.string :exception_type
      t.text :exception_message
      t.text :exception_stacktrace
      t.string :fingerprint, index: true
      t.datetime :deleted_at, index: true

      t.timestamps
    end

    # 2. OpenTelemetry Logs & Exceptions
    create_table :otel_logs do |t|
      t.references :team, null: true, foreign_key: true
      t.string :trace_id, index: true
      t.string :span_id, index: true
      t.datetime :timestamp, null: false, index: true
      t.integer :severity_number, default: 9 # 9 = INFO, 13 = WARN, 17 = ERROR, 21 = FATAL
      t.string :severity_text, default: "INFO", index: true
      t.text :body, null: false
      t.string :service_name, default: "unknown_service", index: true
      t.json :attributes_json, default: {}
      t.json :resource_attributes, default: {}
      t.string :exception_type
      t.text :exception_message
      t.text :exception_stacktrace
      t.string :fingerprint, index: true
      t.datetime :deleted_at, index: true

      t.timestamps
    end

    # 3. OpenTelemetry Fingerprinted Exception Issues
    create_table :otel_exception_issues do |t|
      t.references :team, null: true, foreign_key: true
      t.string :fingerprint, null: false, index: { unique: true }
      t.string :exception_type, null: false
      t.string :title, null: false
      t.text :sample_stacktrace
      t.string :service_name, default: "unknown_service"
      t.integer :occurrences_count, default: 1
      t.datetime :first_seen_at, null: false
      t.datetime :last_seen_at, null: false
      t.string :status, default: "unresolved"
      t.datetime :deleted_at, index: true

      t.timestamps
    end

    # 4. Correlation Link table between Incidents and OTel Spans / Traces
    create_table :incident_otel_correlations do |t|
      t.references :incident, null: false, foreign_key: true
      t.references :otel_span, null: true, foreign_key: true
      t.string :trace_id, null: false, index: true
      t.string :correlation_reason, default: "temporal_outage_window"
      t.datetime :deleted_at, index: true

      t.timestamps
    end
  end
end
