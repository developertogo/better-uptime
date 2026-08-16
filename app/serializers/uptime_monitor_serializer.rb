# frozen_string_literal: true

class UptimeMonitorSerializer
  include JSONAPI::Serializer

  set_type :monitor
  attributes :name, :url, :monitor_type, :check_frequency_seconds,
             :timeout_seconds, :status, :expected_status_code,
             :current_response_time_ms, :uptime_percent_90d,
             :last_checked_at, :last_status_change_at, :created_at

  has_many :incidents, serializer: :incident
end
