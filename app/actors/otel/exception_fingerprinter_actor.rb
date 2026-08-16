# frozen_string_literal: true

require "digest"

module Otel
  class ExceptionFingerprinterActor < Actor
    input :exception_type, type: String, default: -> { nil }, allow_nil: true
    input :exception_message, type: String, default: -> { nil }, allow_nil: true
    input :stacktrace, type: String, default: -> { nil }, allow_nil: true
    input :service_name, type: String, default: -> { "unknown_service" }, allow_nil: true
    input :team, default: -> { nil }, allow_nil: true

    output :fingerprint, type: String, allow_nil: true

    def call
      if exception_type.blank? && exception_message.blank?
        self.fingerprint = nil
        return
      end

      top_frame = stacktrace.to_s.split("\n").first.to_s.strip
      raw_key = "#{service_name}:#{exception_type}:#{exception_message}:#{top_frame}"
      fp = Digest::SHA256.hexdigest(raw_key)[0..31]

      issue = OtelExceptionIssue.find_or_initialize_by(fingerprint: fp)
      now = Time.current

      if issue.new_record?
        issue.team = team
        issue.exception_type = exception_type.presence || "StandardError"
        issue.title = "#{exception_type}: #{exception_message.to_s.truncate(120)}"
        issue.sample_stacktrace = stacktrace
        issue.service_name = service_name
        issue.first_seen_at = now
        issue.last_seen_at = now
        issue.occurrences_count = 1
        issue.status = "unresolved"
      else
        issue.occurrences_count += 1
        issue.last_seen_at = now
      end

      issue.save!
      self.fingerprint = fp
    end
  end
end
