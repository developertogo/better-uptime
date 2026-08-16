# frozen_string_literal: true

module Storage
  module Cache
    class Base
      def read(_key)
        raise NotImplementedError
      end

      def read_multi(*_keys)
        raise NotImplementedError
      end

      def write(_key, _value, expires_in: nil)
        raise NotImplementedError
      end

      def write_multi(_hash, expires_in: nil)
        raise NotImplementedError
      end

      def delete(_key)
        raise NotImplementedError
      end

      def delete_multi(*_keys)
        raise NotImplementedError
      end

      def exist?(_key)
        raise NotImplementedError
      end

      def increment(_key, amount = 1, expires_in: nil)
        raise NotImplementedError
      end

      def clear
        raise NotImplementedError
      end
    end
  end
end
