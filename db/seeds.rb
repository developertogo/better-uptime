# frozen_string_literal: true

puts "========================================================="
puts "🌱 Seeding BetterUptime Production & Development Datasets"
puts "========================================================="

# 1. Clear Existing Data
puts "🧹 Cleaning existing records..."
IncidentOtelCorrelation.destroy_all
OtelSpan.destroy_all
OtelLog.destroy_all
OtelExceptionIssue.destroy_all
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

# 9. Seed OpenTelemetry (OTel) Logs, Traces & Exception Clusters
puts "📡 Creating OpenTelemetry Logs, Spans, and Exceptions..."
now = Time.current

# Clean existing OTel data before seeding
IncidentOtelCorrelation.delete_all
OtelSpan.delete_all
OtelLog.delete_all
OtelExceptionIssue.delete_all

otel_samples = [
  # 1. Critical Database Connection Pool Exhaustion
  {
    service: "auth-service",
    severity_num: 17,
    severity_txt: "ERROR",
    body: "ActiveRecord::ConnectionTimeoutError: could not obtain a connection from the pool within 5.000 seconds (waited 5.002 seconds); all 25 connections in use",
    trace_id: "8a1f2b3c4d5e6f708192a3b4c5d6e7f8",
    span_id: "1a2b3c4d5e6f7081",
    exc_type: "ActiveRecord::ConnectionTimeoutError",
    exc_msg: "could not obtain a connection from the pool within 5.000 seconds (waited 5.002 seconds); all 25 connections in use",
    stacktrace: "activerecord (8.0.5.1) lib/active_record/connection_adapters/abstract/connection_pool.rb:254:in `acquire_connection'\napp/models/user.rb:42:in `authenticate'\napp/controllers/api/v1/auth_controller.rb:19:in `login'",
    attrs: { "db.system" => "postgresql", "db.pool.size" => 25, "db.pool.waiting" => 12, "http.status_code" => 500 },
    duration_ms: 5002,
    span_name: "POST /api/v1/auth/login",
    time_offset: 4.minutes
  },
  # 2. Payment Gateway Stripe Error
  {
    service: "billing-service",
    severity_num: 17,
    severity_txt: "ERROR",
    body: "Stripe::CardError: Card was declined: insufficient_funds (code: 'card_declined')",
    trace_id: "4bf92f3577b34da6a3ce929d0e0e4736",
    span_id: "00f067aa0ba902b7",
    exc_type: "Stripe::CardError",
    exc_msg: "Card was declined: insufficient_funds (code: 'card_declined')",
    stacktrace: "stripe (11.4.0) lib/stripe/api_operations/request.rb:68:in `request'\napp/services/checkout_service.rb:58:in `charge_customer!'\napp/controllers/checkout_controller.rb:28:in `create'",
    attrs: { "stripe.error_code" => "insufficient_funds", "user.id" => "usr_9988", "amount_cents" => 9900, "http.status_code" => 402 },
    duration_ms: 840,
    span_name: "Stripe::Charge.create",
    time_offset: 12.minutes
  },
  # 3. Redis Cache Cluster Eviction Warning
  {
    service: "cache-layer",
    severity_num: 13,
    severity_txt: "WARN",
    body: "Redis::CommandError: OOM command not allowed when used memory > 'maxmemory' (current: 1.98GB / 2.00GB)",
    trace_id: "9c8b7a6f5e4d3c2b1a0f9e8d7c6b5a4f",
    span_id: "fa0b9c8d7e6f5a4b",
    exc_type: "Redis::CommandError",
    exc_msg: "OOM command not allowed when used memory > 'maxmemory'",
    stacktrace: "redis (5.2.0) lib/redis/client.rb:142:in `call'\napp/services/cache_service.rb:33:in `setex'",
    attrs: { "redis.used_memory" => "1.98GB", "redis.maxmemory" => "2.00GB", "cache.key" => "session:tok_991823" },
    duration_ms: 125,
    span_name: "Redis#SETEX",
    time_offset: 25.minutes
  },
  # 4. Elasticsearch Circuit Breaker Tripped
  {
    service: "search-cluster",
    severity_num: 17,
    severity_txt: "ERROR",
    body: "Elasticsearch::Transport::Transport::Errors::ServiceUnavailable: [circuit_breaking_exception] [parent] Data too large, data for [<transport_request>] would be [1048576000/1000mb]",
    trace_id: "e1f2a3b4c5d6e7f80918273645a4b3c2",
    span_id: "3b4c5d6e7f809182",
    exc_type: "Elasticsearch::Transport::Transport::Errors::ServiceUnavailable",
    exc_msg: "[circuit_breaking_exception] [parent] Data too large, data for [<transport_request>] would be [1048576000/1000mb]",
    stacktrace: "elasticsearch-transport (7.17.0) lib/elasticsearch/transport/transport/base.rb:321:in `perform_request'\napp/services/telemetry_indexer.rb:77:in `bulk_insert'",
    attrs: { "es.index" => "production-logs-2026", "es.nodes_online" => 3, "http.status_code" => 503 },
    duration_ms: 1540,
    span_name: "Elasticsearch#bulk",
    time_offset: 45.minutes
  },
  # 5. Upstream Webhook Delivery Failure (Linked to Incident)
  {
    service: "webhook-dispatcher",
    severity_num: 17,
    severity_txt: "ERROR",
    body: "Faraday::ConnectionFailed: execution expired (SSL connect timeout to hooks.slack.com:443)",
    trace_id: "1234567890abcdef1234567890abcdef",
    span_id: "abcdef1234567890",
    exc_type: "Faraday::ConnectionFailed",
    exc_msg: "execution expired (SSL connect timeout to hooks.slack.com:443)",
    stacktrace: "faraday (2.14.3) lib/faraday/adapter/net_http.rb:141:in `request_with_wrapped_block'\napp/jobs/webhook_dispatch_job.rb:22:in `perform'",
    attrs: { "webhook.destination" => "Slack Alerts", "webhook.retry_count" => 3, "http.status_code" => 504 },
    duration_ms: 10005,
    span_name: "WebhookDispatchJob#perform",
    time_offset: 1.hour
  },
  # 6. Informational API Traffic logs
  {
    service: "api-gateway",
    severity_num: 9,
    severity_txt: "INFO",
    body: "GET /api/v1/monitors 200 OK (latency: 38ms, team: 'Acme Corp')",
    trace_id: "77aa88bb99cc00dd11ee22ff33aa44bb",
    span_id: "1122334455667788",
    exc_type: nil,
    exc_msg: nil,
    stacktrace: nil,
    attrs: { "http.method" => "GET", "http.status_code" => 200, "http.route" => "/api/v1/monitors", "client.ip" => "192.168.1.42" },
    duration_ms: 38,
    span_name: "GET /api/v1/monitors",
    time_offset: 2.minutes
  },
  {
    service: "frontend-spa",
    severity_num: 9,
    severity_txt: "INFO",
    body: "GET /dashboard/overview 200 OK (SSR render: 24ms)",
    trace_id: "55aa66bb77cc88dd99ee00ff11aa22bb",
    span_id: "9988776655443322",
    exc_type: nil,
    exc_msg: nil,
    stacktrace: nil,
    attrs: { "http.method" => "GET", "http.status_code" => 200, "http.route" => "/dashboard/overview" },
    duration_ms: 24,
    span_name: "GET /dashboard/overview",
    time_offset: 1.minute
  }
]

# Create grouped issues, logs, and spans
otel_samples.each do |sample|
  t_stamp = now - sample[:time_offset]

  fingerprint = nil
  if sample[:exc_type].present?
    fp_res = Otel::ExceptionFingerprinterActor.call(
      exception_type: sample[:exc_type],
      exception_message: sample[:exc_msg],
      stacktrace: sample[:stacktrace],
      service_name: sample[:service],
      team: prod_team
    )
    fingerprint = fp_res.fingerprint
  end

  # Create Log Record
  OtelLog.create!(
    team: prod_team,
    trace_id: sample[:trace_id],
    span_id: sample[:span_id],
    timestamp: t_stamp,
    severity_number: sample[:severity_num],
    severity_text: sample[:severity_txt],
    body: sample[:body],
    service_name: sample[:service],
    attributes_json: sample[:attrs],
    resource_attributes: { "service.name" => sample[:service], "environment" => "production" },
    exception_type: sample[:exc_type],
    exception_message: sample[:exc_msg],
    exception_stacktrace: sample[:stacktrace],
    fingerprint: fingerprint
  )

  # Create Span Record
  span = OtelSpan.create!(
    team: prod_team,
    trace_id: sample[:trace_id],
    span_id: sample[:span_id],
    name: sample[:span_name],
    kind: "SPAN_KIND_SERVER",
    service_name: sample[:service],
    start_time: t_stamp,
    end_time: t_stamp + (sample[:duration_ms].to_f / 1000.0),
    duration_ms: sample[:duration_ms],
    status_code: sample[:severity_num] >= 17 ? "ERROR" : "OK",
    status_message: sample[:exc_msg],
    attributes_json: sample[:attrs],
    resource_attributes: { "service.name" => sample[:service], "environment" => "production" },
    exception_type: sample[:exc_type],
    exception_message: sample[:exc_msg],
    exception_stacktrace: sample[:stacktrace],
    fingerprint: fingerprint
  )

  # Correlate span with active incident if error
  if span.status_code == "ERROR"
    open_inc = Incident.open.first
    if open_inc
      IncidentOtelCorrelation.find_or_create_by!(
        incident: open_inc,
        otel_span: span,
        trace_id: span.trace_id,
        correlation_reason: "temporal_outage_window"
      )
    end
  end
end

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
puts "   • OTel Logs: #{OtelLog.count}"
puts "   • OTel Trace Spans: #{OtelSpan.count}"
puts "   • OTel Exception Clusters: #{OtelExceptionIssue.count}"
puts "   • Incident-OTel Correlations: #{IncidentOtelCorrelation.count}"
puts "========================================================="
