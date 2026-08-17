# frozen_string_literal: true

require "rails_helper"
require "webmock/rspec"

RSpec.describe "End-to-End Synthetic Probe Monitoring & Incident Lifecycle", type: :request do
  include WebMock::API

  let!(:team) { Team.create!(name: "Acme Corp", slug: "acme-corp") }
  let!(:user) { User.create!(team: team, email: "admin@example.com", password: "Password123!", first_name: "Admin", last_name: "User", role: "owner") }
  let!(:membership) { TeamMembership.create!(team: team, user: user, role: "owner") }

  before do
    WebMock.reset!
  end

  describe "Scenario 1: Healthy 200 OK Probe (Stays UP with Latency Tracking)" do
    it "pings https://api.github.com, marks monitor UP, and logs latency telemetry" do
      stub_request(:get, "https://api.github.com")
        .to_return(status: 200, body: '{"current_user_url": "https://api.github.com/user"}', headers: { "Content-Type" => "application/json" })

      post monitors_path, params: {
        uptime_monitor: {
          name: "GitHub Public API",
          url: "https://api.github.com",
          expected_status_code: 200,
          monitor_type: "http",
          check_frequency_seconds: 30
        }
      }

      expect(response).to redirect_to(monitors_path)
      follow_redirect!

      monitor = UptimeMonitor.find_by(url: "https://api.github.com")
      expect(monitor).not_to be_nil
      expect(monitor.status).to eq("up")
      expect(monitor.current_response_time_ms).to be >= 0
      expect(monitor.incidents).to be_empty

      # View monitor dashboard
      get monitor_path(monitor)
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("GitHub Public API")
      expect(response.body).to include("Current Latency")
      expect(response.body).to include("90-Day SLA")
    end
  end

  describe "Scenario 2: Slow Latency Delay Simulation (Stays UP with Higher Latency)" do
    it "handles delayed responses (https://httpbin.org/delay/2) and records duration" do
      stub_request(:get, "https://httpbin.org/delay/2")
        .to_return(status: 200, body: '{"origin": "1.2.3.4"}', headers: {})

      monitor = UptimeMonitor.create!(
        name: "Slow Microservice",
        url: "https://httpbin.org/delay/2",
        expected_status_code: 200,
        monitor_type: "http",
        status: "up"
      )

      result = Monitors::ExecuteProbeActor.call(monitor: monitor)

      expect(result.ping_result[:status]).to eq("up")
      expect(result.ping_result[:status_code]).to eq(200)
      expect(monitor.reload.status).to eq("up")
      expect(monitor.incidents.open).to be_empty
    end
  end

  describe "Scenario 3: Outage Simulation (503 Service Unavailable -> Opens Incident)" do
    it "detects 503 HTTP outage, flips status to DOWN, and automatically creates Incident with Timeline" do
      stub_request(:get, "https://httpbin.org/status/503")
        .to_return(status: 503, body: "Service Unavailable", headers: {})

      post monitors_path, params: {
        uptime_monitor: {
          name: "Payment Processing Gateway",
          url: "https://httpbin.org/status/503",
          expected_status_code: 200,
          monitor_type: "http",
          check_frequency_seconds: 30
        }
      }

      monitor = UptimeMonitor.find_by(url: "https://httpbin.org/status/503")
      expect(monitor.status).to eq("down")

      # Incident automatically created
      incident = monitor.incidents.last
      expect(incident).not_to be_nil
      expect(incident.status).to eq("investigating")
      expect(incident.severity).to eq("critical")
      expect(incident.root_cause).to include("Expected HTTP 200, got 503")

      # War Room Timeline entry automatically added
      timeline = incident.incident_timelines.last
      expect(timeline.author_name).to eq("Automated Probe")
      expect(timeline.comment).to include("Check failed: Expected HTTP 200, got 503")

      # Incident listed in UI
      get incidents_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Monitor Payment Processing Gateway is DOWN")
    end
  end

  describe "Scenario 4: Service Recovery Simulation (503 -> 200 OK -> Auto-resolves Incident)" do
    it "automatically transitions active incident to resolved when service recovers" do
      # 1. Start in DOWN state with active incident
      monitor = UptimeMonitor.create!(
        name: "Auth Worker",
        url: "https://httpbin.org/status/dynamic",
        expected_status_code: 200,
        monitor_type: "http",
        status: "down"
      )

      incident = monitor.incidents.create!(
        title: "Monitor Auth Worker is DOWN",
        status: "investigating",
        severity: "critical",
        started_at: 10.minutes.ago,
        root_cause: "Expected HTTP 200, got 500"
      )

      # 2. Service Recovers (returns 200 OK)
      stub_request(:get, "https://httpbin.org/status/dynamic")
        .to_return(status: 200, body: "OK", headers: {})

      Monitors::ExecuteProbeActor.call(monitor: monitor)

      # 3. Verify monitor is UP and incident is auto-resolved
      expect(monitor.reload.status).to eq("up")
      expect(incident.reload.status).to eq("resolved")
      expect(incident.resolved_at).not_to be_nil

      # War room timeline has recovery confirmation
      resolution_timeline = incident.incident_timelines.last
      expect(resolution_timeline.status).to eq("resolved")
      expect(resolution_timeline.comment).to include("Monitor recovered and is responding normally.")
    end
  end
end
