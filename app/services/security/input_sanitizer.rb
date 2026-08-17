# frozen_string_literal: true

require "ipaddr"
require "uri"

module Security
  module InputSanitizer
    extend self

    # 1. Unicode-aware international name pattern: letters from any language + single hyphen/apostrophe/space/period
    NAME_FORMAT = /\A[\p{L}\p{M}]+(?:[ '\-\.][\p{L}\p{M}]+)*\z/

    # 2. Dangerous XSS Event Handlers pattern (onload, onerror, onclick, onmouseover, eval, etc.)
    XSS_EVENT_HANDLER_REGEX = /\bon\w+\s*=/i

    # 3. Dangerous URI protocols for XSS (javascript:, vbscript:, data:text/html)
    DANGEROUS_PROTOCOLS_REGEX = /\A\s*(?:javascript|vbscript|data):/i

    # 4. A10: Private / Internal IP ranges for SSRF defense (RFC 1918, RFC 3927 Cloud Metadata, Loopback)
    PRIVATE_IP_RANGES = [
      IPAddr.new("127.0.0.0/8"),      # Loopback
      IPAddr.new("10.0.0.0/8"),       # Private Class A
      IPAddr.new("172.16.0.0/12"),    # Private Class B
      IPAddr.new("192.168.0.0/16"),   # Private Class C
      IPAddr.new("169.254.0.0/16"),   # AWS / GCP Instance Metadata (RFC 3927)
      IPAddr.new("0.0.0.0/8"),        # Current network
      IPAddr.new("::1/128"),          # IPv6 Loopback
      IPAddr.new("fc00::/7"),         # IPv6 Private (Unique Local)
      IPAddr.new("fe80::/10")         # IPv6 Link-local
    ].freeze

    # =========================================================================
    # A03 & A10: Cross-Site Scripting (XSS) & Multi-Layer HTML Sanitization
    # =========================================================================
    def sanitize_text(text)
      return nil if text.nil?

      cleaned = text.to_s.dup
      # 1. Null Byte injection removal (\0)
      cleaned.gsub!(/\0/, "")
      # 2. Non-printable ASCII control characters (\x01-\x08, \x0B, \x0C, \x0E-\x1F, \x7F)
      cleaned.gsub!(/[\x01-\x08\x0B\x0C\x0E-\x1F\x7F]/, "")
      # 3. Strip script, style, iframe, object, embed, svg tags and their inner content
      cleaned.gsub!(/<script\b[^<]*(?:(?!<\/script>)<[^<]*)*<\/script>/i, "")
      cleaned.gsub!(/<style\b[^<]*(?:(?!<\/style>)<[^<]*)*<\/style>/i, "")
      cleaned.gsub!(/<iframe\b[^<]*(?:(?!<\/iframe>)<[^<]*)*<\/iframe>/i, "")
      cleaned.gsub!(/<object\b[^<]*(?:(?!<\/object>)<[^<]*)*<\/object>/i, "")
      cleaned.gsub!(/<embed\b[^<]*(?:(?!<\/embed>)<[^<]*)*<\/embed>/i, "")
      cleaned.gsub!(/<svg\b[^<]*(?:(?!<\/svg>)<[^<]*)*<\/svg>/i, "")
      # 4. Strip any inline event handlers (e.g. onerror=, onclick=)
      cleaned.gsub!(XSS_EVENT_HANDLER_REGEX, "")
      # 5. Strip all remaining HTML tags
      cleaned = ActionController::Base.helpers.strip_tags(cleaned)
      # 6. Normalize whitespaces and trim
      cleaned.gsub(/\s+/, " ").strip
    end

    # Check if text contains potential XSS vectors
    def contains_xss?(text)
      return false if text.blank?
      str = text.to_s
      str.match?(DANGEROUS_PROTOCOLS_REGEX) ||
        str.match?(XSS_EVENT_HANDLER_REGEX) ||
        str.match?(/<\s*(?:script|iframe|object|embed|svg|style|img|body|link|meta)/i)
    end

    # =========================================================================
    # A10: Server-Side Request Forgery (SSRF) & Safe Probe Target Verification
    # =========================================================================
    def safe_probe_url?(url)
      return false unless valid_http_url?(url)
      uri = URI.parse(url.to_s.strip)
      host = uri.host.to_s.downcase

      # Block localhost and cloud metadata aliases
      return false if %w[localhost 127.0.0.1 0.0.0.0 metadata.google.internal instance-data].include?(host)

      # Check if hostname resolves to or represents a private IP address
      begin
        ip = IPAddr.new(host)
        return false if PRIVATE_IP_RANGES.any? { |range| range.include?(ip) }
      rescue IPAddr::InvalidAddressError
        # Valid domain name format
      end

      true
    end

    def valid_http_url?(url)
      return false if url.blank?
      return false if contains_xss?(url)
      uri = URI.parse(url.to_s.strip)
      (uri.is_a?(URI::HTTP) || uri.is_a?(URI::HTTPS)) && uri.host.present? && !url.include?("<") && !url.include?(">")
    rescue URI::InvalidURIError
      false
    end

    def valid_hostname?(hostname)
      return false if hostname.blank?
      return false if contains_xss?(hostname)
      return false if hostname.include?("<") || hostname.include?(">") || hostname.match?(/[\s;]/)
      true
    end

    # =========================================================================
    # A01: Path Traversal & Local File Inclusion (LFI)
    # =========================================================================
    def sanitize_filename(filename)
      return nil if filename.blank?
      # Strip null bytes and directory traversal symbols
      clean = filename.to_s.gsub(/\0/, "").gsub(/[\/\\]/, "")
      clean.gsub(/\A\.+/, "").strip
    end

    # =========================================================================
    # A03: CSV / Formula Injection & Command Execution Defense
    # =========================================================================
    def sanitize_csv_cell(cell)
      return "" if cell.nil?
      str = cell.to_s
      return "'#{str}" if str.start_with?("=", "+", "-", "@", "\t", "\r")
      str
    end

    # =========================================================================
    # A03: CRLF / Header Injection Defense (Single-line sanitizer)
    # =========================================================================
    def sanitize_single_line(text)
      return nil if text.nil?
      sanitize_text(text).gsub(/[\r\n]/, " ")
    end

    # =========================================================================
    # Human Name Format Validation
    # =========================================================================
    def valid_name?(name)
      return false if name.blank?
      return false if contains_xss?(name)
      name.to_s.match?(NAME_FORMAT)
    end

    # =========================================================================
    # Phone Number & Timezone Format Validations
    # =========================================================================
    PHONE_FORMAT = /\A\+?[0-9\s\-\(\)\.]{7,25}\z/

    def valid_phone_number?(phone)
      return true if phone.blank?
      return false if contains_xss?(phone)
      # Must not contain letters or symbols
      phone.to_s.strip.match?(PHONE_FORMAT)
    end

    def valid_timezone?(tz)
      return true if tz.blank?
      return false if contains_xss?(tz)
      # Valid timezone should be in IANA/Rails time zone database
      ActiveSupport::TimeZone[tz.to_s.strip].present? || TZInfo::Timezone.get(tz.to_s.strip).present?
    rescue TZInfo::InvalidTimezoneIdentifier
      false
    end

    # =========================================================================
    # SAML / OIDC Entity ID Validation (OWASP Top 10 Hardened)
    # =========================================================================
    # An Entity ID is typically a URI (https://... or urn:...) or domain identifier.
    # Must be free of quotes, spaces, SQL operators, and script tags.
    ENTITY_ID_FORMAT = /\A(?:https?:\/\/[^\s"'<>\\]+|urn:[a-z0-9][a-z0-9\-_:.]*)\z/i

    def valid_entity_id?(entity_id)
      return true if entity_id.blank?
      return false if contains_xss?(entity_id)
      return false if entity_id.include?("'") || entity_id.include?('"') || entity_id.include?(" ") || entity_id.include?(";") || entity_id.include?("--")
      
      entity_id.to_s.strip.match?(ENTITY_ID_FORMAT)
    end

    # =========================================================================
    # Generic Safe Name / Title / Token Validator (OWASP Top 10)
    # =========================================================================
    # Enforces clean printable text without XSS tags, quotes, semicolons, or SQL comments
    def valid_safe_title?(title)
      return false if title.blank?
      return false if contains_xss?(title)
      str = title.to_s
      return false if str.include?("<") || str.include?(">") || str.include?("'") || str.include?('"') || str.include?(";") || str.include?("--")
      true
    end
  end
end
