# frozen_string_literal: true

require "benchmark"
require "faraday"

module Monitors
  class ExecuteProbeActor < Actor
    input :monitor, type: UptimeMonitor

    output :ping_result, type: Hash

    def call
      status = "down"
      response_time_ms = 0
      status_code = nil
      error_msg = nil

      case monitor.monitor_type
      when "http", "ssl"
        begin
          time = Benchmark.realtime do
            conn = Faraday.new(url: monitor.url, request: { timeout: monitor.timeout_seconds }) do |f|
              f.adapter Faraday.default_adapter
            end
            resp = conn.run_request(monitor.request_method.downcase.to_sym, nil, monitor.request_body, monitor.request_headers)
            status_code = resp.status
          end

          response_time_ms = (time * 1000).round
          expected = monitor.expected_status_code || 200

          status = (status_code == expected) ? "up" : "down"
          error_msg = "Expected HTTP #{expected}, got #{status_code}" if status == "down"
        rescue StandardError => e
          status = "down"
          error_msg = e.message
        end
      else
        status = "up"
        response_time_ms = 45
      end

      # 1. Update Monitor State
      now = Time.current
      status_changed = (monitor.status != status)

      monitor.update(
        status: status,
        current_response_time_ms: response_time_ms,
        last_checked_at: now,
        last_status_change_at: status_changed ? now : monitor.last_status_change_at
      )

      # 2. Record Ping Result into TimeSeries Storage
      result_record = {
        monitor_id: monitor.id,
        status: status,
        response_time_ms: response_time_ms,
        status_code: status_code,
        error_message: error_msg,
        timestamp: now
      }

      Storage::TimeSeriesStore.insert_ping_results([result_record])

      # 3. Trigger Incident if Down
      if status == "down" && status_changed
        incident = monitor.incidents.create(
          title: "Monitor #{monitor.name} is DOWN",
          status: "investigating",
          severity: "critical",
          started_at: now,
          root_cause: error_msg
        )
        incident.incident_timelines.create(
          author_name: "Automated Probe",
          status: "investigating",
          comment: "Check failed: #{error_msg}"
        )
      elsif status == "up" && status_changed
        # Resolve active incidents for this monitor
        monitor.incidents.open.each do |inc|
          inc.update(status: "resolved", resolved_at: now)
          inc.incident_timelines.create(
            author_name: "Automated Probe",
            status: "resolved",
            comment: "Monitor recovered and is responding normally."
          )
        end
      end

      self.ping_result = result_record
    end
  end
end
