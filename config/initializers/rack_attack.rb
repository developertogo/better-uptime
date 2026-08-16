# frozen_string_literal: true

class Rack::Attack
  # 1. Store in our swappable CacheStore / MemoryStore
  Rack::Attack.cache.store = ActiveSupport::Cache::MemoryStore.new

  # 2. Always allow localhost requests in development
  safelist("allow-localhost") do |req|
    req.ip == "127.0.0.1" || req.ip == "::1"
  end

  # 3. Throttle all requests by IP (e.g. 300 req/min)
  throttle("req/ip", limit: 300, period: 1.minute) do |req|
    req.ip unless req.path.start_with?("/assets")
  end

  # 4. Throttle API V1 requests (e.g. 1000 req/min per IP)
  throttle("api/v1/ip", limit: 1000, period: 1.minute) do |req|
    req.ip if req.path.start_with?("/api/v1")
  end

  # 5. Throttle Monitor Creation to prevent spam (e.g. 20 monitors/minute per IP)
  throttle("monitors/create/ip", limit: 20, period: 1.minute) do |req|
    req.ip if req.path == "/monitors" && req.post?
  end

  # 6. Block known malicious scanner user agents / path traversals
  blocklist("block-bad-scanners") do |req|
    req.path =~ /(\.env|\.git|\.php|wp-admin|phpinfo)/ ||
      req.user_agent =~ /(masscan|zgrab|nmap|sqlmap|nikto)/i
  end

  # 7. Custom 429 Response in JSON:API format
  self.throttled_responder = lambda do |_req|
    headers = {
      "Content-Type" => "application/json",
      "Retry-After" => "60"
    }
    body = {
      errors: [
        {
          status: "429",
          title: "Too Many Requests",
          detail: "Rate limit exceeded. Please retry after 60 seconds."
        }
      ]
    }.to_json

    [429, headers, [body]]
  end
end
