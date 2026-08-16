# frozen_string_literal: true

module Otel
  class CorrelateTraceToIncidentActor < Actor
    input :span, type: OtelSpan
    input :team, default: -> { nil }, allow_nil: true

    def call
      return unless span.present? && (span.status_code == "ERROR" || span.exception_type.present?)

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
