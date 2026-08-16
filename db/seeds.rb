# frozen_string_literal: true

puts "========================================================="
puts "🌱 Seeding BetterUptime Production & Development Datasets"
puts "========================================================="

# 1. Clear Existing Data
puts "🧹 Cleaning existing records..."
IncidentTimeline.destroy_all
Incident.destroy_all
StatusPageComponent.destroy_all
StatusPage.destroy_all
UptimeMonitor.destroy_all
OnCallSchedule.destroy_all
TeamMembership.destroy_all
ApiKey.destroy_all
OrganizationSetting.destroy_all
BillingSubscription.destroy_all
SsoConfiguration.destroy_all
User.destroy_all
Team.destroy_all

# 2. Seed Teams & Organizations
puts "🏢 Creating Teams & Organizations..."
prod_team = Team.create!(
  name: "Production Engineering",
  slug: "production",
  plan: "pro"
)

staging_team = Team.create!(
  name: "Core Platform Team",
  slug: "core-platform",
  plan: "enterprise"
)

# 3. Seed Users
puts "👥 Creating Users & Team Members..."
admin_user = User.create!(
  team: prod_team,
  first_name: "Alex",
  last_name: "Rivera",
  email: "admin@betteruptime.com",
  password: "Password123!",
  password_confirmation: "Password123!",
  role: "owner",
  time_zone: "America/New_York",
  phone_number: "+1 (555) 234-5678",
  totp_enabled: true
)

sre_user = User.create!(
  team: prod_team,
  first_name: "Jordan",
  last_name: "Lee",
  email: "jordan@betteruptime.com",
  password: "Password123!",
  password_confirmation: "Password123!",
  role: "admin",
  time_zone: "America/Los_Angeles",
  phone_number: "+1 (555) 876-5432",
  totp_enabled: false
)

dev_user = User.create!(
  team: prod_team,
  first_name: "Morgan",
  last_name: "Chen",
  email: "morgan@betteruptime.com",
  password: "Password123!",
  password_confirmation: "Password123!",
  role: "member",
  time_zone: "Europe/London",
  phone_number: "+44 20 7946 0912",
  totp_enabled: false
)

# Team Memberships
TeamMembership.create!(team: prod_team, user: admin_user, role: "owner")
TeamMembership.create!(team: prod_team, user: sre_user, role: "admin")
TeamMembership.create!(team: prod_team, user: dev_user, role: "member")

# 4. Seed Settings Subsystems
puts "⚙️ Configuring Organization, SSO, and Billing Settings..."
OrganizationSetting.create!(
  team: prod_team,
  company_name: "Acme Global Infrastructure Inc.",
  billing_email: "finance@acme.com",
  primary_color: "#2563EB",
  logo_url: "https://betteruptime.com/assets/logo.png",
  dark_mode_default: true,
  email_alerts_enabled: true,
  sms_alerts_enabled: true,
  slack_alerts_enabled: true,
  slack_webhook_url: "https://hooks.slack.com/services/T00000000/B00000000/XXXXXXXXXXXXXXXXXXXXXXXX"
)

BillingSubscription.create!(
  team: prod_team,
  stripe_customer_id: "cus_Nb98Fh2ksl9a",
  stripe_subscription_id: "sub_1Msd89salkdf",
  plan_name: "Pro",
  status: "active",
  monitors_limit: 50,
  heartbeats_limit: 50,
  status_pages_limit: 10,
  current_period_end: 30.days.from_now
)

SsoConfiguration.create!(
  team: prod_team,
  enabled: true,
  provider: "saml",
  idp_entity_id: "https://identity.acme.com/saml/metadata",
  idp_sso_url: "https://identity.acme.com/saml/sso",
  idp_certificate: "-----BEGIN CERTIFICATE-----\nMIIDXTCCAkWgAwIBAgIJAL9...\n-----END CERTIFICATE-----",
  enforce_sso: false
)

# API Keys
ApiKey.generate_for(prod_team, name: "Production Terraform Token")
ApiKey.generate_for(prod_team, name: "Kubernetes Healthcheck Agent")

# 5. Seed Uptime Monitors
puts "🌐 Creating Uptime Monitors..."
monitors_data = [
  {
    name: "Production API Gateway",
    url: "https://api.github.com",
    monitor_type: "http",
    check_frequency_seconds: 30,
    timeout_seconds: 5,
    status: "up",
    expected_status_code: 200,
    current_response_time_ms: 142,
    uptime_percent_90d: 99.98,
    last_checked_at: 1.minute.ago
  },
  {
    name: "Telemetry Ingestion Pipeline",
    url: "https://httpbin.org/status/200",
    monitor_type: "http",
    check_frequency_seconds: 60,
    timeout_seconds: 10,
    status: "up",
    expected_status_code: 200,
    current_response_time_ms: 284,
    uptime_percent_90d: 99.95,
    last_checked_at: 2.minutes.ago
  },
  {
    name: "Customer Web Application",
    url: "https://betterstack.com",
    monitor_type: "http",
    check_frequency_seconds: 60,
    timeout_seconds: 8,
    status: "up",
    expected_status_code: 200,
    current_response_time_ms: 118,
    uptime_percent_90d: 100.0,
    last_checked_at: 30.seconds.ago
  },
  {
    name: "Payment Processing Webhook Worker",
    url: "https://httpbin.org/status/503",
    monitor_type: "http",
    check_frequency_seconds: 30,
    timeout_seconds: 5,
    status: "down",
    expected_status_code: 200,
    current_response_time_ms: 950,
    uptime_percent_90d: 98.42,
    last_checked_at: 10.seconds.ago
  },
  {
    name: "Global DNS Resolution (US-East)",
    url: "8.8.8.8",
    monitor_type: "ping",
    check_frequency_seconds: 120,
    timeout_seconds: 3,
    status: "up",
    expected_status_code: 200,
    current_response_time_ms: 22,
    uptime_percent_90d: 100.0,
    last_checked_at: 1.minute.ago
  }
]

created_monitors = monitors_data.map do |data|
  UptimeMonitor.create!(data)
end

# 6. Seed Incidents & Timelines
puts "🚨 Creating Incidents & War Room Timeline..."
incident_1 = Incident.create!(
  monitor: created_monitors[3], # Payment Processing Webhook Worker (Down)
  title: "503 Service Unavailable on Payment Webhook",
  severity: "critical",
  status: "investigating",
  root_cause: "Upstream third-party payment settlement gateway latency timeout exceeded 5000ms threshold.",
  started_at: 24.minutes.ago,
  acknowledged_at: 18.minutes.ago
)

IncidentTimeline.create!(
  incident: incident_1,
  author_name: "Automated Probe Engine",
  status: "investigating",
  comment: "HTTP probe failed: Expected HTTP 200, received HTTP 503 from endpoint after 5120ms.",
  created_at: 24.minutes.ago
)

IncidentTimeline.create!(
  incident: incident_1,
  author_name: "Alex Rivera",
  status: "identified",
  comment: "Identified degraded connection pool on banking partner ingress node. Rerouting traffic to secondary backup gateway.",
  created_at: 18.minutes.ago
)

incident_2 = Incident.create!(
  monitor: created_monitors[0], # API Gateway
  title: "Elevated 5xx Error Rate on OAuth Token Exchange",
  severity: "major",
  status: "resolved",
  root_cause: "Stale Redis session cache keys caused token validation deadlocks under peak traffic.",
  started_at: 3.hours.ago,
  acknowledged_at: 2.hours.ago + 45.minutes,
  resolved_at: 1.hour.ago
)

IncidentTimeline.create!(
  incident: incident_2,
  author_name: "Jordan Lee",
  status: "resolved",
  comment: "Purged degraded cache shard and restarted token auth cluster. Latencies back under 150ms.",
  created_at: 1.hour.ago
)

# 7. Seed Status Pages & Components
puts "📢 Creating Public Status Pages..."
status_page = StatusPage.create!(
  name: "Acme Global Systems Status",
  subdomain: "status",
  custom_domain: "status.acmewidgets.com",
  headline: "All Core Systems Operational",
  is_public: true
)

StatusPageComponent.create!(
  status_page: status_page,
  monitor: created_monitors[0],
  name: "REST API & Ingress Gateway",
  status: "operational",
  position: 1
)

StatusPageComponent.create!(
  status_page: status_page,
  monitor: created_monitors[2],
  name: "Customer Web Console",
  status: "operational",
  position: 2
)

StatusPageComponent.create!(
  status_page: status_page,
  monitor: created_monitors[3],
  name: "Payment Processing & Webhooks",
  status: "degraded",
  position: 3
)

StatusPageComponent.create!(
  status_page: status_page,
  monitor: created_monitors[4],
  name: "Global DNS & CDN Anycast Edge",
  status: "operational",
  position: 4
)

# 8. Seed On-Call Schedules
puts "📅 Creating On-Call Rotations..."
OnCallSchedule.create!(
  name: "24/7 Primary SRE Escalation Rotation",
  time_zone: "America/New_York",
  rotation_type: "weekly"
)

OnCallSchedule.create!(
  name: "Secondary Infrastructure Support Rotation",
  time_zone: "UTC",
  rotation_type: "daily"
)

puts "========================================================="
puts "✅ Successfully Seeded Database!"
puts "   • Teams: #{Team.count}"
puts "   • Users: #{User.count}"
puts "   • Team Memberships: #{TeamMembership.count}"
puts "   • Monitors: #{UptimeMonitor.count}"
puts "   • Incidents: #{Incident.count}"
puts "   • Incident Timeline Entries: #{IncidentTimeline.count}"
puts "   • Status Pages: #{StatusPage.count}"
puts "   • Status Components: #{StatusPageComponent.count}"
puts "   • On-Call Schedules: #{OnCallSchedule.count}"
puts "   • API Keys: #{ApiKey.count}"
puts "   • Organization Settings: #{OrganizationSetting.count}"
puts "   • Billing Subscriptions: #{BillingSubscription.count}"
puts "   • SSO Configs: #{SsoConfiguration.count}"
puts "========================================================="
