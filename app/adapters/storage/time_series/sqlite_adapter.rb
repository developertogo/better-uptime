# frozen_string_literal: true

module Storage
  module TimeSeries
    class SqliteAdapter < Base
      class MetricRecord < ActiveRecord::Base
        self.table_name = "telemetry_metrics"
      end

      class LogRecord < ActiveRecord::Base
        self.table_name = "telemetry_logs"
      end

      class TraceRecord < ActiveRecord::Base
        self.table_name = "telemetry_traces"
      end

      class PingResultRecord < ActiveRecord::Base
        self.table_name = "monitor_ping_results"
      end

      def insert_metrics(records)
        return true if records.empty?

        formatted = records.map do |r|
          {
            name: r[:name].to_s,
            value: r[:value].to_f,
            tags: (r[:tags] || {}).to_json,
            timestamp: r[:timestamp] || Time.current
          }
        end
        MetricRecord.insert_all(formatted)
        true
      end

      def query_metrics(metric_name:, from:, to:, resolution: :minute, tags: {})
        MetricRecord.where(name: metric_name)
                    .where("timestamp >= ? AND timestamp <= ?", from, to)
                    .order(:timestamp)
                    .pluck(:timestamp, :value)
      end

      def insert_logs(records)
        return true if records.empty?

        formatted = records.map do |r|
          {
            service_name: r[:service_name].to_s,
            severity: (r[:severity] || "info").to_s.downcase,
            message: r[:message].to_s,
            attributes_json: (r[:attributes] || {}).to_json,
            timestamp: r[:timestamp] || Time.current
          }
        end
        LogRecord.insert_all(formatted)
        true
      end

      def query_logs(service_name: nil, severity: nil, query: nil, from:, to:, limit: 100, cursor: nil)
        rel = LogRecord.where("timestamp >= ? AND timestamp <= ?", from, to)
        rel = rel.where(service_name: service_name) if service_name.present?
        rel = rel.where(severity: severity.to_s.downcase) if severity.present?
        rel = rel.where("message LIKE ?", "%#{query}%") if query.present?
        rel = rel.where("id < ?", cursor) if cursor.present?

        rel.order(timestamp: :desc, id: :desc).limit(limit).map do |log|
          {
            id: log.id,
            service_name: log.service_name,
            severity: log.severity,
            message: log.message,
            attributes: JSON.parse(log.attributes_json.presence || "{}"),
            timestamp: log.timestamp
          }
        end
      end

      def insert_traces(records)
        return true if records.empty?

        formatted = records.map do |r|
          {
            trace_id: r[:trace_id].to_s,
            span_id: r[:span_id].to_s,
            parent_span_id: r[:parent_span_id]&.to_s,
            name: r[:name].to_s,
            service_name: r[:service_name].to_s,
            duration_ms: r[:duration_ms].to_f,
            status_code: r[:status_code],
            attributes_json: (r[:attributes] || {}).to_json,
            timestamp: r[:timestamp] || Time.current
          }
        end
        TraceRecord.insert_all(formatted)
        true
      end

      def query_trace(trace_id)
        TraceRecord.where(trace_id: trace_id.to_s).order(:timestamp).map do |span|
          {
            trace_id: span.trace_id,
            span_id: span.span_id,
            parent_span_id: span.parent_span_id,
            name: span.name,
            service_name: span.service_name,
            duration_ms: span.duration_ms,
            status_code: span.status_code,
            attributes: JSON.parse(span.attributes_json.presence || "{}"),
            timestamp: span.timestamp
          }
        end
      end

      def insert_ping_results(records)
        return true if records.empty?

        formatted = records.map do |r|
          {
            monitor_id: r[:monitor_id],
            status: r[:status].to_s,
            response_time_ms: r[:response_time_ms].to_i,
            status_code: r[:status_code],
            ip_address: r[:ip_address],
            error_message: r[:error_message],
            timestamp: r[:timestamp] || Time.current
          }
        end
        PingResultRecord.insert_all(formatted)
        true
      end

      def query_ping_results(monitor_id:, from:, to:, limit: 1000)
        PingResultRecord.where(monitor_id: monitor_id)
                        .where("timestamp >= ? AND timestamp <= ?", from, to)
                        .order(timestamp: :asc)
                        .limit(limit)
                        .map do |p|
          {
            id: p.id,
            monitor_id: p.monitor_id,
            status: p.status,
            response_time_ms: p.response_time_ms,
            status_code: p.status_code,
            ip_address: p.ip_address,
            error_message: p.error_message,
            timestamp: p.timestamp
          }
        end
      end
    end
  end
end
