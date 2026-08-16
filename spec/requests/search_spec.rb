# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Global Command Palette Search", type: :request do
  let!(:monitor) { UptimeMonitor.create!(name: "Telemetry Pipeline", url: "https://httpbin.org/status/200", monitor_type: "http") }
  let!(:incident) { Incident.create!(monitor: monitor, title: "Latency Spike Alert", status: "investigating", started_at: Time.current) }
  let!(:status_page) { StatusPage.create!(name: "Acme Customer Status", subdomain: "acme-cust") }

  describe "GET /search" do
    it "returns matched monitors, incidents, and status pages in JSON" do
      get "/search", params: { q: "Telemetry" }
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)

      expect(json["monitors"].first["name"]).to eq("Telemetry Pipeline")
      expect(json["monitors"].first["path"]).to eq(monitor_path(monitor))
    end

    it "searches across incidents by title" do
      get "/search", params: { q: "Latency" }
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)

      expect(json["incidents"].first["name"]).to eq("Latency Spike Alert")
      expect(json["incidents"].first["path"]).to eq(incident_path(incident))
    end

    it "searches across status pages by name" do
      get "/search", params: { q: "Customer" }
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)

      expect(json["status_pages"].first["name"]).to eq("Acme Customer Status")
    end

    it "returns empty arrays when query is blank" do
      get "/search", params: { q: "" }
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["monitors"]).to be_empty
    end
  end
end
