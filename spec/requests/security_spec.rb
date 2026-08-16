# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Rack::Attack Security & Rate Limiting", type: :request do
  before do
    Rack::Attack.enabled = true
    Rack::Attack.cache.store = ActiveSupport::Cache::MemoryStore.new
    Rack::Attack.reset!
  end

  after do
    Rack::Attack.enabled = false
  end

  it "blocks malicious scanning user agents" do
    get "/monitors", headers: { "HTTP_USER_AGENT" => "sqlmap/1.5", "REMOTE_ADDR" => "198.51.100.1" }
    expect(response).to have_http_status(:forbidden)
  end

  it "blocks path traversal probes for sensitive files" do
    get "/.env", headers: { "REMOTE_ADDR" => "198.51.100.2" }
    expect(response).to have_http_status(:forbidden)
  end

  it "throttles abusive API requests over the limit" do
    Rack::Attack.throttle("test_api_throttle", limit: 3, period: 1.minute) do |req|
      req.ip if req.path.start_with?("/api/v1")
    end

    4.times do
      get "/api/v1/monitors", headers: { "REMOTE_ADDR" => "198.51.100.3" }
    end

    expect(response).to have_http_status(:too_many_requests)
    json = JSON.parse(response.body)
    expect(json["errors"].first["status"]).to eq("429")
  end
end
