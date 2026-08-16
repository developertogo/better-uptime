# frozen_string_literal: true

module Otel
  class IngestPayloadActor < Actor
    input :params, type: Hash
    input :team, default: -> { nil }, allow_nil: true
    input :payload_type, default: -> { :logs }

    output :ingested, type: Array

    def call
      self.ingested = case payload_type.to_sym
                      when :logs
                        process_logs
                      when :traces
                        process_traces
                      else
                        []
                      end
    end

    private

    def process_logs
      payload_map = params.respond_to?(:with_indifferent_access) ? params.with_indifferent_access : params
      resource_logs = payload_map[:resourceLogs] || payload_map["resourceLogs"] || []
      result = []

      resource_logs.each do |r_log|
        r_map = r_log.respond_to?(:with_indifferent_access) ? r_log.with_indifferent_access : r_log
        res_attrs = extract_key_values(r_map.dig(:resource, :attributes) || r_map.dig("resource", "attributes"))
        service_name = res_attrs["service.name"] || "unknown_service"

        scope_logs = r_map[:scopeLogs] || r_map["scopeLogs"] || []
        scope_logs.each do |s_log|
          s_map = s_log.respond_to?(:with_indifferent_access) ? s_log.with_indifferent_access : s_log
          log_records = s_map[:logRecords] || s_map["logRecords"] || []
          log_records.each do |rec|
            rec_map = rec.respond_to?(:with_indifferent_access) ? rec.with_indifferent_access : rec
            time_unix = (rec_map[:timeUnixNano] || rec_map["timeUnixNano"]).to_i
            timestamp = time_unix.positive? ? Time.at(time_unix / 1_000_000_000.0) : Time.current

            body_obj = rec_map[:body] || rec_map["body"]
            body_str = if body_obj.is_a?(Hash)
                         body_obj[:stringValue] || body_obj["stringValue"] || body_obj.to_s
                       else
                         body_obj.to_s
                       end

            attrs = extract_key_values(rec_map[:attributes] || rec_map["attributes"])

            exc_type = attrs["exception.type"]
            exc_msg = attrs["exception.message"]
            exc_stack = attrs["exception.stacktrace"]

            fingerprint = nil
            if exc_type.present? || exc_msg.present?
              fp_result = Otel::ExceptionFingerprinterActor.call(
                exception_type: exc_type,
                exception_message: exc_msg,
                stacktrace: exc_stack,
                service_name: service_name,
                team: team
              )
              fingerprint = fp_result.fingerprint
            end

            log_entry = OtelLog.create!(
              team: team,
              trace_id: rec_map[:traceId] || rec_map["traceId"],
              span_id: rec_map[:spanId] || rec_map["spanId"],
              timestamp: timestamp,
              severity_number: (rec_map[:severityNumber] || rec_map["severityNumber"] || 9).to_i,
              severity_text: (rec_map[:severityText] || rec_map["severityText"] || "INFO").to_s,
              body: body_str,
              service_name: service_name,
              attributes_json: attrs,
              resource_attributes: res_attrs,
              exception_type: exc_type,
              exception_message: exc_msg,
              exception_stacktrace: exc_stack,
              fingerprint: fingerprint
            )
            result << log_entry
          end
        end
      end
      result
    end

    def process_traces
      payload_map = params.respond_to?(:with_indifferent_access) ? params.with_indifferent_access : params
      resource_spans = payload_map[:resourceSpans] || payload_map["resourceSpans"] || []
      result = []

      resource_spans.each do |r_span|
        r_map = r_span.respond_to?(:with_indifferent_access) ? r_span.with_indifferent_access : r_span
        res_attrs = extract_key_values(r_map.dig(:resource, :attributes) || r_map.dig("resource", "attributes"))
        service_name = res_attrs["service.name"] || "unknown_service"

        scope_spans = r_map[:scopeSpans] || r_map["scopeSpans"] || []
        scope_spans.each do |s_span|
          s_map = s_span.respond_to?(:with_indifferent_access) ? s_span.with_indifferent_access : s_span
          spans = s_map[:spans] || s_map["spans"] || []
          spans.each do |sp|
            sp_map = sp.respond_to?(:with_indifferent_access) ? sp.with_indifferent_access : sp
            start_nano = (sp_map[:startTimeUnixNano] || sp_map["startTimeUnixNano"]).to_i
            end_nano = (sp_map[:endTimeUnixNano] || sp_map["endTimeUnixNano"]).to_i

            start_time = start_nano.positive? ? Time.at(start_nano / 1_000_000_000.0) : Time.current
            end_time = end_nano.positive? ? Time.at(end_nano / 1_000_000_000.0) : (start_time + 0.1)
            duration_ms = [((end_time - start_time) * 1000).to_i, 0].max

            attrs = extract_key_values(sp_map[:attributes] || sp_map["attributes"])
            status_obj = sp_map[:status] || sp_map["status"] || {}
            raw_status_code = status_obj.is_a?(Hash) ? (status_obj[:code] || status_obj["code"]) : nil
            status_code = raw_status_code == "STATUS_CODE_ERROR" ? "ERROR" : (raw_status_code || "OK")
            status_msg = status_obj.is_a?(Hash) ? (status_obj[:message] || status_obj["message"]) : nil

            exc_type = attrs["exception.type"]
            exc_msg = attrs["exception.message"]
            exc_stack = attrs["exception.stacktrace"]

            fingerprint = nil
            if exc_type.present? || exc_msg.present?
              fp_result = Otel::ExceptionFingerprinterActor.call(
                exception_type: exc_type,
                exception_message: exc_msg,
                stacktrace: exc_stack,
                service_name: service_name,
                team: team
              )
              fingerprint = fp_result.fingerprint
            end

            span_record = OtelSpan.create!(
              team: team,
              trace_id: sp_map[:traceId] || sp_map["traceId"],
              span_id: sp_map[:spanId] || sp_map["spanId"],
              parent_span_id: sp_map[:parentSpanId] || sp_map["parentSpanId"],
              name: sp_map[:name] || sp_map["name"],
              kind: sp_map[:kind] || sp_map["kind"] || "SPAN_KIND_SERVER",
              service_name: service_name,
              start_time: start_time,
              end_time: end_time,
              duration_ms: duration_ms,
              status_code: status_code,
              status_message: status_msg,
              attributes_json: attrs,
              events_json: sp_map[:events] || sp_map["events"] || [],
              resource_attributes: res_attrs,
              exception_type: exc_type,
              exception_message: exc_msg,
              exception_stacktrace: exc_stack,
              fingerprint: fingerprint
            )

            Otel::CorrelateTraceToIncidentActor.call(span: span_record, team: team)
            result << span_record
          end
        end
      end
      result
    end

    def extract_key_values(attributes_array)
      return {} unless attributes_array.is_a?(Array)

      attributes_array.each_with_object({}) do |item, hash|
        item_hash = item.respond_to?(:with_indifferent_access) ? item.with_indifferent_access : item
        key = item_hash[:key] || item_hash["key"]
        val_obj = item_hash[:value] || item_hash["value"]
        
        val = if val_obj.is_a?(Hash)
                val_obj[:stringValue] || val_obj["stringValue"] ||
                val_obj[:intValue] || val_obj["intValue"] ||
                val_obj[:boolValue] || val_obj["boolValue"] ||
                val_obj[:doubleValue] || val_obj["doubleValue"] ||
                val_obj.to_s
              else
                val_obj.to_s
              end

        hash[key] = val if key.present?
      end
    end
  end
end
