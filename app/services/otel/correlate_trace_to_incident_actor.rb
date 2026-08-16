# frozen_string_literal: true

module Otel
  class CorrelateTraceToIncidentActor
    def self.call(span:, team: nil)
      return unless span.present? && (span.status_code == "ERROR" || span.exception_type.present?)

      # Look for active incidents during the span execution window
      incident = Incident.open
                         .where("started_at <= ? AND (resolved_at IS NULL OR resolved_at >= ?)", span.end_time, span.start_time)
                         .order(started_at: :desc)
                         .first

      if incident.present?
        IncidentOtelCorrelation.find_or_create_by!(
          incident: incident,
          otel_span: span,
          trace_id: span.trace_id,
          correlation_reason: "runtime_span_exception"
        )
      end
    end
  end
end
