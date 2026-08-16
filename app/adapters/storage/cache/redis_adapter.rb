# frozen_string_literal: true

module Storage
  module Cache
    class RedisAdapter < Base
      attr_reader :redis

      def initialize(redis_url = ENV.fetch("REDIS_URL", "redis://localhost:6379/0"))
        require "redis"
        @redis = ::Redis.new(url: redis_url)
      end

      def read(key)
        val = @redis.get(key.to_s)
        val ? Marshal.load(val) : nil
      rescue StandardError
        nil
      end

      def read_multi(*keys)
        keys = keys.flatten.map(&:to_s)
        return {} if keys.empty?

        values = @redis.mget(*keys)
        keys.zip(values).each_with_object({}) do |(k, v), res|
          res[k] = v ? Marshal.load(v) : nil
        rescue StandardError
          res[k] = nil
        end
      end

      def write(key, value, expires_in: nil)
        binary_val = Marshal.dump(value)
        if expires_in
          @redis.setex(key.to_s, expires_in.to_i, binary_val)
        else
          @redis.set(key.to_s, binary_val)
        end
        true
      end

      def write_multi(hash, expires_in: nil)
        return true if hash.empty?

        @redis.pipelined do |pipeline|
          hash.each do |k, v|
            binary_val = Marshal.dump(v)
            if expires_in
              pipeline.setex(k.to_s, expires_in.to_i, binary_val)
            else
              pipeline.set(k.to_s, binary_val)
            end
          end
        end
        true
      end

      def delete(key)
        @redis.del(key.to_s) > 0
      end

      def delete_multi(*keys)
        keys = keys.flatten.map(&:to_s)
        return 0 if keys.empty?

        @redis.del(*keys)
      end

      def exist?(key)
        @redis.exists?(key.to_s)
      end

      def increment(key, amount = 1, expires_in: nil)
        val = @redis.incrby(key.to_s, amount)
        @redis.expire(key.to_s, expires_in.to_i) if expires_in
        val
      end

      def clear
        @redis.flushdb
      end
    end
  end
end
