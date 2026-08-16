# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::V1::Monitors", type: :request do
  let!(:team) { Team.create!(name: "Test Team", slug: "test-team") }
  let!(:api_key_pair) { ApiKey.generate_for(team, name: "Test API Key") }
  let!(:raw_token) { api_key_pair[1] }
  let!(:auth_headers) { { "HTTP_AUTHORIZATION" => "Bearer #{raw_token}" } }
  let!(:monitor) { UptimeMonitor.create!(name: "Test API", url: "https://api.test.com", status: "up") }

  describe "GET /api/v1/monitors" do
    it "returns paginated monitors in JSON:API format" do
      get "/api/v1/monitors", headers: auth_headers

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)

      expect(json).to have_key("data")
      expect(json).to have_key("meta")
      expect(json["data"].first["type"]).to eq("monitor")
      expect(json["data"].first["attributes"]["name"]).to eq("Test API")
    end
  end

  describe "GET /api/v1/monitors/:id" do
    it "returns specific monitor details" do
      get "/api/v1/monitors/#{monitor.id}", headers: auth_headers

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["data"]["id"]).to eq(monitor.id.to_s)
    end
  end

  describe "DELETE /api/v1/monitors/:id" do
    it "deletes a monitor" do
      expect {
        delete "/api/v1/monitors/#{monitor.id}", headers: auth_headers
      }.to change(UptimeMonitor, :count).by(-1)

      expect(response).to have_http_status(:no_content)
      expect(monitor.reload.deleted_at).to be_present
    end
  end
end
