# frozen_string_literal: true

module Storage
  module Cache
    class SqliteAdapter < Base
      class Entry < ActiveRecord::Base
        self.table_name = "cache_entries"
        self.primary_key = "key"

        scope :valid, -> { where("expires_at IS NULL OR expires_at > ?", Time.current) }
        scope :expired, -> { where("expires_at <= ?", Time.current) }
      end

      def read(key)
        entry = Entry.valid.find_by(key: key.to_s)
        return nil unless entry

        Marshal.load(entry.value)
      rescue StandardError
        nil
      end

      def read_multi(*keys)
        keys = keys.flatten.map(&:to_s)
        entries = Entry.valid.where(key: keys).index_by(&:key)
        
        keys.each_with_object({}) do |key, result|
          entry = entries[key]
          result[key] = entry ? Marshal.load(entry.value) : nil
        rescue StandardError
          result[key] = nil
        end
      end

      def write(key, value, expires_in: nil)
        expires_at = expires_in ? Time.current + expires_in : nil
        binary_val = Marshal.dump(value)
        now = Time.current

        Entry.upsert(
          {
            key: key.to_s,
            value: binary_val,
            expires_at: expires_at,
            created_at: now
          },
          unique_by: :key
        )
        true
      end

      def write_multi(hash, expires_in: nil)
        expires_at = expires_in ? Time.current + expires_in : nil
        now = Time.current

        records = hash.map do |k, v|
          {
            key: k.to_s,
            value: Marshal.dump(v),
            expires_at: expires_at,
            created_at: now
          }
        end

        Entry.upsert_all(records, unique_by: :key) if records.any?
        true
      end

      def delete(key)
        Entry.where(key: key.to_s).delete_all > 0
      end

      def delete_multi(*keys)
        keys = keys.flatten.map(&:to_s)
        Entry.where(key: keys).delete_all
      end

      def exist?(key)
        Entry.valid.exists?(key: key.to_s)
      end

      def increment(key, amount = 1, expires_in: nil)
        current = read(key) || 0
        new_val = current.to_i + amount
        write(key, new_val, expires_in: expires_in)
        new_val
      end

      def clear
        Entry.delete_all
      end

      # High-performance batch cleanup for expired entries
      def cleanup_expired(batch_size: 1000)
        Entry.expired.limit(batch_size).delete_all
      end
    end
  end
end
