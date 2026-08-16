# frozen_string_literal: true

module Storage
  module TimeSeries
    class Base
      def insert_metrics(_records)
        raise NotImplementedError
      end

      def query_metrics(metric_name:, from:, to:, resolution: :minute, tags: {})
        raise NotImplementedError
      end

      def insert_logs(_records)
        raise NotImplementedError
      end

      def query_logs(service_name: nil, severity: nil, query: nil, from:, to:, limit: 100, cursor: nil)
        raise NotImplementedError
      end

      def insert_traces(_records)
        raise NotImplementedError
      end

      def query_trace(trace_id)
        raise NotImplementedError
      end

      def insert_ping_results(_records)
        raise NotImplementedError
      end

      def query_ping_results(monitor_id:, from:, to:, limit: 1000)
        raise NotImplementedError
      end
    end
  end
end
