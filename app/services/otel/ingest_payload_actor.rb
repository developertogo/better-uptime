# frozen_string_literal: true

module Otel
  class IngestPayloadActor
    def self.call(params:, team: nil, payload_type: :logs)
      case payload_type
      when :logs
        process_logs(params, team)
      when :traces
        process_traces(params, team)
      end
    end

    def self.process_logs(payload, team)
      resource_logs = payload["resourceLogs"] || []
      ingested = []

      resource_logs.each do |r_log|
        res_attrs = extract_key_values(r_log.dig("resource", "attributes"))
        service_name = res_attrs["service.name"] || "unknown_service"

        (r_log["scopeLogs"] || []).each do |s_log|
          (s_log["logRecords"] || []).each do |rec|
            time_unix = rec["timeUnixNano"].to_i
            timestamp = time_unix.positive? ? Time.at(time_unix / 1_000_000_000.0) : Time.current

            body_str = rec.dig("body", "stringValue") || rec["body"].to_s
            attrs = extract_key_values(rec["attributes"])

            exc_type = attrs["exception.type"]
            exc_msg = attrs["exception.message"]
            exc_stack = attrs["exception.stacktrace"]

            fingerprint = nil
            if exc_type.present? || exc_msg.present?
              fingerprint = Otel::ExceptionFingerprinterActor.call(
                exception_type: exc_type,
                exception_message: exc_msg,
                stacktrace: exc_stack,
                service_name: service_name,
                team: team
              )
            end

            log_entry = OtelLog.create!(
              team: team,
              trace_id: rec["traceId"],
              span_id: rec["spanId"],
              timestamp: timestamp,
              severity_number: rec["severityNumber"] || 9,
              severity_text: rec["severityText"] || "INFO",
              body: body_str,
              service_name: service_name,
              attributes_json: attrs,
              resource_attributes: res_attrs,
              exception_type: exc_type,
              exception_message: exc_msg,
              exception_stacktrace: exc_stack,
              fingerprint: fingerprint
            )
            ingested << log_entry
          end
        end
      end
      ingested
    end

    def self.process_traces(payload, team)
      resource_spans = payload["resourceSpans"] || []
      ingested = []

      resource_spans.each do |r_span|
        res_attrs = extract_key_values(r_span.dig("resource", "attributes"))
        service_name = res_attrs["service.name"] || "unknown_service"

        (r_span["scopeSpans"] || []).each do |s_span|
          (s_span["spans"] || []).each do |sp|
            start_nano = sp["startTimeUnixNano"].to_i
            end_nano = sp["endTimeUnixNano"].to_i

            start_time = start_nano.positive? ? Time.at(start_nano / 1_000_000_000.0) : Time.current
            end_time = end_nano.positive? ? Time.at(end_nano / 1_000_000_000.0) : (start_time + 0.1)
            duration_ms = [((end_time - start_time) * 1000).to_i, 0].max

            attrs = extract_key_values(sp["attributes"])
            status_code = sp.dig("status", "code") == "STATUS_CODE_ERROR" ? "ERROR" : (sp.dig("status", "code") || "OK")
            status_msg = sp.dig("status", "message")

            exc_type = attrs["exception.type"]
            exc_msg = attrs["exception.message"]
            exc_stack = attrs["exception.stacktrace"]

            fingerprint = nil
            if exc_type.present? || exc_msg.present?
              fingerprint = Otel::ExceptionFingerprinterActor.call(
                exception_type: exc_type,
                exception_message: exc_msg,
                stacktrace: exc_stack,
                service_name: service_name,
                team: team
              )
            end

            span_record = OtelSpan.create!(
              team: team,
              trace_id: sp["traceId"],
              span_id: sp["spanId"],
              parent_span_id: sp["parentSpanId"],
              name: sp["name"],
              kind: sp["kind"] || "SPAN_KIND_SERVER",
              service_name: service_name,
              start_time: start_time,
              end_time: end_time,
              duration_ms: duration_ms,
              status_code: status_code,
              status_message: status_msg,
              attributes_json: attrs,
              events_json: sp["events"] || [],
              resource_attributes: res_attrs,
              exception_type: exc_type,
              exception_message: exc_msg,
              exception_stacktrace: exc_stack,
              fingerprint: fingerprint
            )

            # Correlate span with active incident if error
            Otel::CorrelateTraceToIncidentActor.call(span: span_record, team: team)
            ingested << span_record
          end
        end
      end
      ingested
    end

    def self.extract_key_values(attributes_array)
      return {} unless attributes_array.is_a?(Array)

      attributes_array.each_with_object({}) do |item, hash|
        key = item["key"]
        val = item.dig("value", "stringValue") || 
              item.dig("value", "intValue") || 
              item.dig("value", "boolValue") || 
              item.dig("value", "doubleValue") ||
              item["value"].to_s
        hash[key] = val if key.present?
      end
    end
  end
end
