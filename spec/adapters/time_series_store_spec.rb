# frozen_string_literal: true

require "rails_helper"

RSpec.describe Storage::TimeSeriesStore do
  before do
    Storage::TimeSeriesStore.reset!
  end

  describe "SQLite Adapter" do
    it "inserts and queries monitor ping results" do
      now = Time.current
      records = [
        { monitor_id: 1, status: "up", response_time_ms: 120, status_code: 200, timestamp: now - 10.seconds },
        { monitor_id: 1, status: "up", response_time_ms: 145, status_code: 200, timestamp: now - 5.seconds },
        { monitor_id: 1, status: "down", response_time_ms: 0, status_code: 500, error_message: "Connection Timeout", timestamp: now }
      ]

      Storage::TimeSeriesStore.insert_ping_results(records)

      results = Storage::TimeSeriesStore.query_ping_results(monitor_id: 1, from: now - 1.minute, to: now + 1.minute)
      expect(results.length).to eq(3)
      expect(results.last[:status]).to eq("down")
      expect(results.last[:error_message]).to eq("Connection Timeout")
    end

    it "inserts and queries logs" do
      now = Time.current
      logs = [
        { service_name: "web", severity: "info", message: "GET /monitors 200 OK", timestamp: now - 2.seconds },
        { service_name: "probe-runner", severity: "error", message: "HTTP request failed for host example.com", timestamp: now }
      ]

      Storage::TimeSeriesStore.insert_logs(logs)

      results = Storage::TimeSeriesStore.query_logs(severity: "error", from: now - 1.minute, to: now + 1.minute)
      expect(results.length).to eq(1)
      expect(results.first[:service_name]).to eq("probe-runner")
    end
  end
end
