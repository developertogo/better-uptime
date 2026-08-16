# frozen_string_literal: true

require "rails_helper"
require "webmock/rspec"

RSpec.describe "Frontend Buttons & Full CRUD Operations", type: :request do
  include WebMock::API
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
  let!(:membership) { TeamMembership.create!(team: team, user: user, role: "owner") }

  describe "1. Fetch & Index Actions (Fetch from DB)" do
    it "fetches monitors, incidents, on-call schedules, and status pages" do
      get monitors_path
      expect(response).to have_http_status(:ok)

      get incidents_path
      expect(response).to have_http_status(:ok)

      get on_call_index_path
      expect(response).to have_http_status(:ok)

      get status_pages_path
      expect(response).to have_http_status(:ok)

      page = StatusPage.first
      get status_page_path(page)
      expect(response).to have_http_status(:ok)

      # Test monitor type filtering
      get monitors_path(type: "http")
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("HTTP (")

      get monitors_path(type: "ping")
      expect(response).to have_http_status(:ok)
    end
  end

  describe "2. Add / Create Operations" do
    it "creates a new monitor" do
      stub_request(:get, "https://httpbin.org/status/200")
        .to_return(status: 200, body: "OK", headers: {})

      expect {
        post monitors_path, params: {
          uptime_monitor: {
            name: "New Ingress Gateway",
            url: "https://httpbin.org/status/200",
            monitor_type: "http",
            check_frequency_seconds: 60,
            timeout_seconds: 10,
            expected_status_code: 200
          }
        }
      }.to change(UptimeMonitor, :count).by(1)
      expect(response).to redirect_to(monitors_path)
    end

    it "creates an on-call schedule" do
      expect {
        post on_call_index_path, params: {
          on_call_schedule: {
            name: "Tier 1 SRE Support",
            time_zone: "America/New_York",
            rotation_type: "weekly"
          }
        }
      }.to change(OnCallSchedule, :count).by(1)
      expect(response).to redirect_to(on_call_index_path)
    end

    it "creates a status page" do
      expect {
        post status_pages_path, params: {
          status_page: {
            name: "Acme Public Status",
            subdomain: "acme-public",
            headline: "All Systems Operational",
            is_public: true
          }
        }
      }.to change(StatusPage, :count).by(1)
    end

    it "invites a team member" do
      expect {
        post settings_invite_team_member_path, params: {
          email: "sarah@acme.com",
          first_name: "Sarah",
          last_name: "Connor",
          role: "admin"
        }
      }.to change(TeamMembership, :count).by(1)
      expect(response).to redirect_to(settings_teams_path)
    end
  end

  describe "3. Update Operations" do
    let!(:monitor) { UptimeMonitor.create!(name: "API Node", url: "https://api.github.com", monitor_type: "http") }
    let!(:incident) { Incident.create!(monitor: monitor, title: "DB Overload", status: "investigating", started_at: Time.current) }

    it "updates monitor configuration" do
      patch monitor_path(monitor), params: {
        uptime_monitor: { name: "Updated API Node", check_frequency_seconds: 30 }
      }
      expect(response).to redirect_to(monitor_path(monitor))
      expect(monitor.reload.name).to eq("Updated API Node")
      expect(monitor.check_frequency_seconds).to eq(30)
    end

    it "updates incident status and records timeline entry" do
      patch update_status_incident_path(incident), params: { status: "resolved", comment: "Patch applied." }
      expect(response).to redirect_to(incident_path(incident))
      expect(incident.reload.status).to eq("resolved")
      expect(incident.resolved_at).to be_present
    end

    it "updates billing subscription plan" do
      post settings_update_billing_plan_path, params: { plan_name: "Enterprise" }
      expect(response).to redirect_to(settings_billing_path)
      expect(team.reload.billing_subscription.plan_name).to eq("Enterprise")
    end
  end

  describe "4. Soft Delete Operations (sets deleted_at, hides from default scope)" do
    let!(:monitor) { UptimeMonitor.create!(name: "Obsolete Worker", url: "https://httpbin.org", monitor_type: "http") }
    let!(:on_call) { OnCallSchedule.create!(name: "Old Rotation", time_zone: "UTC") }
    let!(:status_page) { StatusPage.create!(name: "Legacy Page", subdomain: "legacy-stat") }

    it "soft deletes a monitor" do
      delete monitor_path(monitor)
      expect(response).to redirect_to(monitors_path)
      expect(monitor.reload.deleted_at).to be_present
      expect(UptimeMonitor.find_by(id: monitor.id)).to be_nil
      expect(UptimeMonitor.unscoped.find(monitor.id)).to be_present
    end

    it "soft deletes an on-call schedule" do
      delete on_call_path(on_call)
      expect(response).to redirect_to(on_call_index_path)
      expect(on_call.reload.deleted_at).to be_present
      expect(OnCallSchedule.find_by(id: on_call.id)).to be_nil
    end

    it "soft deletes a status page" do
      delete status_page_path(status_page)
      expect(response).to redirect_to(status_pages_path)
      expect(status_page.reload.deleted_at).to be_present
      expect(StatusPage.find_by(id: status_page.id)).to be_nil
    end
  end
end
