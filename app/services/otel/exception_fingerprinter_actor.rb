# frozen_string_literal: true

require "digest"

module Otel
  class ExceptionFingerprinterActor
    def self.call(exception_type:, exception_message:, stacktrace: nil, service_name: "unknown_service", team: nil)
      return nil if exception_type.blank? && exception_message.blank?

      # 1. Normalize and extract top frames
      top_frame = stacktrace.to_s.split("\n").first.to_s.strip
      raw_key = "#{service_name}:#{exception_type}:#{exception_message}:#{top_frame}"
      fingerprint = Digest::SHA256.hexdigest(raw_key)[0..31]

      # 2. Find or create grouped issue
      issue = OtelExceptionIssue.find_or_initialize_by(fingerprint: fingerprint)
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
      fingerprint
    end
  end
end
