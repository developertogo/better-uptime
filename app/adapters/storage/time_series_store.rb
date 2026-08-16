# frozen_string_literal: true

module Storage
  class TimeSeriesStore
    class << self
      def current
        @current ||= build_adapter
      end

      def reset!
        @current = nil
      end

      def driver
        ENV.fetch("TIMESERIES_STORE_DRIVER", "sqlite").to_s.downcase
      end

      delegate :insert_metrics, :query_metrics,
               :insert_logs, :query_logs,
               :insert_traces, :query_trace,
               :insert_ping_results, :query_ping_results,
               to: :current

      private

      def build_adapter
        case driver
        when "clickhouse"
          Storage::TimeSeries::ClickhouseAdapter.new
        else
          Storage::TimeSeries::SqliteAdapter.new
        end
      end
    end
  end
end
