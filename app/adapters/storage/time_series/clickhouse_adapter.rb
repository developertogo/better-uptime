# frozen_string_literal: true

module Storage
  module TimeSeries
    class ClickhouseAdapter < Base
      attr_reader :url, :database

      def initialize(url = ENV.fetch("CLICKHOUSE_URL", "http://localhost:8123"), database = ENV.fetch("CLICKHOUSE_DATABASE", "better_uptime"))
        @url = url
        @database = database
        @client = Faraday.new(url: @url) do |f|
          f.request :url_encoded
          f.adapter Faraday.default_adapter
        end
      end

      def insert_metrics(records)
        return true if records.empty?
        # ClickHouse JSONEachRow bulk format
        payload = records.map(&:to_json).join("\n")
        execute("INSERT INTO #{database}.telemetry_metrics FORMAT JSONEachRow", payload)
        true
      end

      def query_metrics(metric_name:, from:, to:, resolution: :minute, tags: {})
        sql = "SELECT timestamp, value FROM #{database}.telemetry_metrics WHERE name = '#{metric_name}' AND timestamp >= '#{from.iso8601}' AND timestamp <= '#{to.iso8601}' ORDER BY timestamp FORMAT JSON"
        res = execute(sql)
        JSON.parse(res.body)["data"].map { |r| [Time.parse(r["timestamp"]), r["value"].to_f] }
      end

      def insert_logs(records)
        return true if records.empty?
        payload = records.map(&:to_json).join("\n")
        execute("INSERT INTO #{database}.telemetry_logs FORMAT JSONEachRow", payload)
        true
      end

      def query_logs(service_name: nil, severity: nil, query: nil, from:, to:, limit: 100, cursor: nil)
        clauses = ["timestamp >= '#{from.iso8601}'", "timestamp <= '#{to.iso8601}'"]
        clauses << "service_name = '#{service_name}'" if service_name.present?
        clauses << "severity = '#{severity.to_s.downcase}'" if severity.present?
        clauses << "message LIKE '%#{query}%'" if query.present?
        clauses << "id < #{cursor}" if cursor.present?

        sql = "SELECT * FROM #{database}.telemetry_logs WHERE #{clauses.join(' AND ')} ORDER BY timestamp DESC LIMIT #{limit} FORMAT JSON"
        res = execute(sql)
        JSON.parse(res.body)["data"]
      end

      def insert_traces(records)
        return true if records.empty?
        payload = records.map(&:to_json).join("\n")
        execute("INSERT INTO #{database}.telemetry_traces FORMAT JSONEachRow", payload)
        true
      end

      def query_trace(trace_id)
        sql = "SELECT * FROM #{database}.telemetry_traces WHERE trace_id = '#{trace_id}' ORDER BY timestamp FORMAT JSON"
        res = execute(sql)
        JSON.parse(res.body)["data"]
      end

      def insert_ping_results(records)
        return true if records.empty?
        payload = records.map(&:to_json).join("\n")
        execute("INSERT INTO #{database}.monitor_ping_results FORMAT JSONEachRow", payload)
        true
      end

      def query_ping_results(monitor_id:, from:, to:, limit: 1000)
        sql = "SELECT * FROM #{database}.monitor_ping_results WHERE monitor_id = #{monitor_id.to_i} AND timestamp >= '#{from.iso8601}' AND timestamp <= '#{to.iso8601}' ORDER BY timestamp ASC LIMIT #{limit} FORMAT JSON"
        res = execute(sql)
        JSON.parse(res.body)["data"]
      end

      private

      def execute(query, body = nil)
        @client.post do |req|
          req.params["query"] = query
          req.body = body if body.present?
        end
      end
    end
  end
end
