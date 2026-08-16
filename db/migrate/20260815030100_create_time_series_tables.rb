# frozen_string_literal: true

class CreateTimeSeriesTables < ActiveRecord::Migration[8.0]
  def change
    # 1. Telemetry Metrics
    create_table :telemetry_metrics do |t|
      t.string :name, null: false
      t.float :value, null: false
      t.json :tags, default: {}
      t.datetime :timestamp, null: false
    end
    add_index :telemetry_metrics, [:name, :timestamp]

    # 2. Telemetry Logs
    create_table :telemetry_logs do |t|
      t.string :service_name, null: false
      t.string :severity, null: false
      t.text :message, null: false
      t.json :attributes_json, default: {}
      t.datetime :timestamp, null: false
    end
    add_index :telemetry_logs, [:service_name, :severity, :timestamp]
    add_index :telemetry_logs, :timestamp

    # 3. Telemetry Traces / Spans
    create_table :telemetry_traces do |t|
      t.string :trace_id, null: false
      t.string :span_id, null: false
      t.string :parent_span_id
      t.string :name, null: false
      t.string :service_name, null: false
      t.float :duration_ms, null: false
      t.integer :status_code
      t.json :attributes_json, default: {}
      t.datetime :timestamp, null: false
    end
    add_index :telemetry_traces, [:trace_id, :span_id]
    add_index :telemetry_traces, [:service_name, :timestamp]

    # 4. Monitor Ping Results
    create_table :monitor_ping_results do |t|
      t.bigint :monitor_id, null: false
      t.string :status, null: false # 'up', 'down', 'degraded'
      t.integer :response_time_ms, null: false
      t.integer :status_code
      t.string :ip_address
      t.text :error_message
      t.datetime :timestamp, null: false
    end
    add_index :monitor_ping_results, [:monitor_id, :timestamp]
    add_index :monitor_ping_results, :timestamp
  end
end
