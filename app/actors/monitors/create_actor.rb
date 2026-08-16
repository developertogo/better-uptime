# frozen_string_literal: true

module Monitors
  class CreateActor < Actor
    input :params, type: Hash

    output :monitor, type: UptimeMonitor

    def call
      self.monitor = UptimeMonitor.new(
        name: params[:name],
        url: params[:url],
        monitor_type: params[:monitor_type] || "http",
        check_frequency_seconds: params[:check_frequency_seconds] || 60,
        timeout_seconds: params[:timeout_seconds] || 10,
        expected_status_code: params[:expected_status_code] || 200,
        request_method: params[:request_method] || "GET"
      )

      fail!(error: monitor.errors.full_messages.to_sentence) unless monitor.save
    end
  end
end
