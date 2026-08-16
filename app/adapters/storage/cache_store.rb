# frozen_string_literal: true

module Storage
  class CacheStore
    class << self
      def current
        @current ||= build_adapter
      end

      def reset!
        @current = nil
      end

      def driver
        ENV.fetch("CACHE_STORE_DRIVER", "sqlite").to_s.downcase
      end

      delegate :read, :read_multi, :write, :write_multi, :delete, :delete_multi, :exist?, :increment, :clear, to: :current

      private

      def build_adapter
        case driver
        when "redis"
          Storage::Cache::RedisAdapter.new
        else
          Storage::Cache::SqliteAdapter.new
        end
      end
    end
  end
end
