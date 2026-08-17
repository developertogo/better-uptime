# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Settings Subsystem", type: :request do
  let!(:team) { Team.create!(name: "Acme Corp", slug: "acme-corp") }
  let!(:user) do
    User.create!(
      team: team,
      email: "admin@acme.com",
      password: "Password123!",
      password_confirmation: "Password123!",
      first_name: "Admin",
      last_name: "User",
      role: "owner"
    )
  end

  describe "GET /settings/*" do
    it "renders all 10 settings sub-pages successfully" do
      get "/settings/account"
      expect(response).to have_http_status(:ok)

      get "/settings/security"
      expect(response).to have_http_status(:ok)

      get "/settings/look-n-feel"
      expect(response).to have_http_status(:ok)

      get "/settings/push-notifications"
      expect(response).to have_http_status(:ok)

      get "/settings/organization/edit"
      expect(response).to have_http_status(:ok)

      get "/settings/teams"
      expect(response).to have_http_status(:ok)

      get "/settings/usage"
      expect(response).to have_http_status(:ok)

      get "/settings/billing"
      expect(response).to have_http_status(:ok)

      get "/settings/sso"
      expect(response).to have_http_status(:ok)

      get "/settings/global-api-tokens"
      expect(response).to have_http_status(:ok)
    end
  end

  describe "PATCH /settings/account" do
    it "updates personal account information" do
      patch "/settings/account", params: {
        user: {
          first_name: "Alexander",
          last_name: "Hamilton",
          time_zone: "America/New_York",
          phone_number: "+15551234567"
        }
      }
      expect(response).to redirect_to(settings_account_path)
      follow_redirect!
      expect(response.body).to include("Account settings updated successfully")
    end
  end

  describe "PATCH /settings/security" do
    it "updates password when meeting complexity requirements" do
      patch "/settings/security", params: {
        password: "NewStrongPassword99!",
        password_confirmation: "NewStrongPassword99!"
      }
      expect(response).to redirect_to(settings_security_path)
      follow_redirect!
      expect(response.body).to include("Security credentials updated successfully")
    end
  end

  describe "API Tokens Management" do
    it "creates a new API Token and shows the raw token flash" do
      post "/settings/global-api-tokens", params: { name: "Kubernetes Healthcheck Key" }
      expect(response).to redirect_to(settings_api_tokens_path)
      follow_redirect!
      expect(response.body).to include("API Token created successfully")
      expect(response.body).to include("bu_")
    end
  end
end
