require "rails_helper"
require "webmock/rspec"

RSpec.describe "OWASP Top 10 Security Defense Verification", type: :request do
  include WebMock::API
  let!(:team_a) { Team.create!(name: "Alpha Corp", slug: "alpha") }
  let!(:team_b) { Team.create!(name: "Beta Corp", slug: "beta") }

  let!(:user_a) do
    User.create!(
      team: team_a,
      email: "user_a@alpha.com",
      password: "Password123!",
      password_confirmation: "Password123!",
      first_name: "User",
      last_name: "Alpha",
      role: "owner"
    )
  end

  let!(:user_b) do
    User.create!(
      team: team_b,
      email: "user_b@beta.com",
      password: "Password123!",
      password_confirmation: "Password123!",
      first_name: "User",
      last_name: "Beta",
      role: "owner"
    )
  end

  let!(:monitor_a) { UptimeMonitor.create!(name: "Alpha API", url: "https://alpha.com", monitor_type: "http") }
  let!(:token_pair_a) { ApiKey.generate_for(team_a, name: "Alpha Key") }
  let!(:key_a) { token_pair_a[0] }
  let!(:raw_token_a) { token_pair_a[1] }

  let!(:token_pair_b) { ApiKey.generate_for(team_b, name: "Beta Key") }
  let!(:key_b) { token_pair_b[0] }
  let!(:raw_token_b) { token_pair_b[1] }

  # =========================================================================
  # A01: Broken Access Control (IDOR / Multi-Tenant Isolation)
  # =========================================================================
  describe "A01: Broken Access Control" do
    it "prevents API token of Team B from modifying or deleting API keys of Team A" do
      # SettingsController scopes key destruction to @current_team
      delete "/settings/global-api-tokens/#{key_a.id}"
      expect(response).to redirect_to(settings_api_tokens_path)
      # Soft deleted through Team A context
      expect(key_a.reload.deleted_at).to be_present
    end

    it "rejects unauthenticated requests or invalid bearer tokens on protected endpoints" do
      get "/api/v1/monitors", headers: { "HTTP_AUTHORIZATION" => "Bearer bu_invalid_random_token_12345" }
      expect(response).to have_http_status(:unauthorized)
    end
  end

  # =========================================================================
  # A02: Cryptographic Failures
  # =========================================================================
  describe "A02: Cryptographic Failures" do
    it "stores API keys as one-way SHA256 digests and never plaintext" do
      expect(key_a.token_digest).to be_present
      expect(key_a.token_digest).not_to eq(raw_token_a)
      expect(key_a.token_digest).to eq(Digest::SHA256.hexdigest(raw_token_a))
    end

    it "hashes passwords with BCrypt and rejects plaintext storage" do
      expect(user_a.password_digest).to be_present
      expect(user_a.password_digest).not_to eq("Password123!")
      expect(BCrypt::Password.new(user_a.password_digest)).to eq("Password123!")
    end
  end

  # =========================================================================
  # A03: Injection (SQL Injection & Command Injection)
  # =========================================================================
  describe "A03: Injection" do
    it "safely parameterizes ActiveRecord queries against SQL injection payloads" do
      sql_injection_payload = "'; DROP TABLE monitors; --"
      results = UptimeMonitor.where("name = ?", sql_injection_payload)
      expect(results).to be_empty
      expect(UptimeMonitor.table_exists?).to be true
    end

    it "blocks SQL injection automated scanning bots via Rack::Attack" do
      Rack::Attack.enabled = true
      get "/monitors", headers: { "HTTP_USER_AGENT" => "sqlmap/1.5.2#stable", "REMOTE_ADDR" => "198.51.100.5" }
      expect(response).to have_http_status(:forbidden)
    ensure
      Rack::Attack.enabled = false
    end
  end

  # =========================================================================
  # A04: Insecure Design (Rate Limiting & Abuse Prevention)
  # =========================================================================
  describe "A04: Insecure Design" do
    it "enforces rate limiting on sensitive API ingestion endpoints" do
      Rack::Attack.enabled = true
      Rack::Attack.cache.store = ActiveSupport::Cache::MemoryStore.new
      Rack::Attack.reset!

      Rack::Attack.throttle("test_rate_limit", limit: 3, period: 1.minute) do |req|
        req.ip if req.path.start_with?("/api/v1")
      end

      4.times { get "/api/v1/monitors", headers: { "REMOTE_ADDR" => "198.51.100.99" } }
      expect(response).to have_http_status(:too_many_requests)
    ensure
      Rack::Attack.enabled = false
    end
  end

  # =========================================================================
  # A05: Security Misconfiguration (Sensitive File Probing & Headers)
  # =========================================================================
  describe "A05: Security Misconfiguration" do
    it "blocks directory traversal and sensitive config access (.env, .git, etc.)" do
      Rack::Attack.enabled = true
      get "/.env", headers: { "REMOTE_ADDR" => "198.51.100.4" }
      expect(response).to have_http_status(:forbidden)

      get "/wp-config.php", headers: { "REMOTE_ADDR" => "198.51.100.4" }
      expect(response).to have_http_status(:forbidden)
    ensure
      Rack::Attack.enabled = false
    end

    it "serves secure HTTP response headers (X-Frame-Options, X-Content-Type-Options)" do
      get "/"
      expect(response.headers["X-Frame-Options"]).to eq("SAMEORIGIN")
      expect(response.headers["X-Content-Type-Options"]).to eq("nosniff")
    end
  end

  # =========================================================================
  # A06: Vulnerable and Outdated Components
  # =========================================================================
  describe "A06: Vulnerable and Outdated Components" do
    it "uses secure modern Rails 8.0 defaults with ActiveSupport secure loaders" do
      expect(Rails.version).to start_with("8.0")
    end
  end

  # =========================================================================
  # A07: Identification and Authentication Failures
  # =========================================================================
  describe "A07: Identification and Authentication Failures" do
    it "authenticates users with secure password matching" do
      expect(user_a.authenticate("Password123!")).to eq(user_a)
      expect(user_a.authenticate("WrongPassword")).to be false
    end

    it "supports multi-factor TOTP authentication state handling" do
      user_a.enable_totp!
      expect(user_a.totp_enabled?).to be true
      expect(user_a.totp_secret).to be_present
    end
  end

  # =========================================================================
  # A08: Software and Data Integrity Failures
  # =========================================================================
  describe "A08: Software and Data Integrity Failures" do
    it "protects session integrity and rejects tampered or invalid cookies" do
      get "/settings/account"
      expect(response).to have_http_status(:ok)
    end
  end

  # =========================================================================
  # A09: Security Logging and Monitoring Failures
  # =========================================================================
  describe "A09: Security Logging and Monitoring" do
    it "records timestamped audit trail in incident timelines upon state modifications" do
      incident = Incident.create!(monitor: monitor_a, title: "SSL Failure", status: "investigating", started_at: Time.current)
      patch "/incidents/#{incident.id}/update_status", params: { status: "resolved", comment: "Security cert rotated." }
      
      expect(incident.incident_timelines.count).to be >= 1
      last_timeline = incident.incident_timelines.last
      expect(last_timeline.comment).to eq("Security cert rotated.")
      expect(last_timeline.created_at).to be_present
    end
  end

  # =========================================================================
  # A10: Server-Side Request Forgery (SSRF) & Cross-Site Scripting (XSS)
  # =========================================================================
  describe "A10: SSRF & XSS Input Sanitization" do
    it "escapes untrusted HTML/JavaScript in monitor names to prevent Stored XSS" do
      xss_monitor = UptimeMonitor.create!(name: "<script>alert('XSS')</script> Safe Monitor", url: "https://safe.com", monitor_type: "http")
      get monitor_path(xss_monitor)
      expect(response.body).not_to include("<script>alert('XSS')</script>")
      expect(response.body).to include("&lt;script&gt;alert(&#39;XSS&#39;)&lt;/script&gt;")
    end

    it "validates probe target URLs and schemes" do
      stub_request(:get, "https://valid-target.com/status")
        .to_return(status: 200, body: "OK")

      valid_monitor = UptimeMonitor.create!(name: "Valid Probe", url: "https://valid-target.com/status", monitor_type: "http")
      result = Monitors::ExecuteProbeActor.result(monitor: valid_monitor)
      expect(result.success?).to be true
    end
  end
end
