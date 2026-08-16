# frozen_string_literal: true

require "rails_helper"

RSpec.describe "OpenTelemetry (OTel) OTLP Ingestion & Correlation Engine", type: :request do
  let!(:team) { Team.create!(name: "Acme Corp", slug: "acme-corp") }
  let!(:api_key_record) { ApiKey.generate_for(team, name: "OTel Collector Key") }
  let(:raw_token) { api_key_record.first }

  describe "1. Standard OTel OTLP Logs Ingestion (POST /v1/logs)" do
    it "ingests standard OTLP JSON logs and extracts structured attributes" do
      payload = {
        "resourceLogs" => [
          {
            "resource" => {
              "attributes" => [
                { "key" => "service.name", "value" => { "stringValue" => "payment-service" } }
              ]
            },
            "scopeLogs" => [
              {
                "logRecords" => [
                  {
                    "timeUnixNano" => (Time.current.to_f * 1_000_000_000).to_i.to_s,
                    "severityNumber" => 17,
                    "severityText" => "ERROR",
                    "body" => { "stringValue" => "Stripe::CardError: Card was declined" },
                    "traceId" => "4bf92f3577b34da6a3ce929d0e0e4736",
                    "spanId" => "00f067aa0ba902b7",
                    "attributes" => [
                      { "key" => "exception.type", "value" => { "stringValue" => "Stripe::CardError" } },
                      { "key" => "exception.message", "value" => { "stringValue" => "Card was declined" } },
                      { "key" => "exception.stacktrace", "value" => { "stringValue" => "app/services/charge.rb:25:in `call'" } },
                      { "key" => "http.status_code", "value" => { "intValue" => 500 } }
                    ]
                  }
                ]
              }
            ]
          }
        ]
      }

      headers = {
        "CONTENT_TYPE" => "application/json",
        "HTTP_AUTHORIZATION" => "Bearer #{raw_token}"
      }

      post "/v1/logs", params: payload.to_json, headers: headers
      expect(response).to have_http_status(:ok)

      log = OtelLog.last
      expect(log).not_to be_nil
      expect(log.service_name).to eq("payment-service")
      expect(log.severity_text).to eq("ERROR")
      expect(log.exception_type).to eq("Stripe::CardError")
      expect(log.fingerprint).not_to be_nil
    end
  end

  describe "2. Standard OTel OTLP Traces Ingestion (POST /v1/traces)" do
    it "ingests spans and computes latency duration" do
      now_nano = (Time.current.to_f * 1_000_000_000).to_i
      payload = {
        "resourceSpans" => [
          {
            "resource" => {
              "attributes" => [
                { "key" => "service.name", "value" => { "stringValue" => "auth-service" } }
              ]
            },
            "scopeSpans" => [
              {
                "spans" => [
                  {
                    "traceId" => "a1b2c3d4e5f60718293a4b5c6d7e8f90",
                    "spanId" => "12345678abcdef01",
                    "name" => "POST /api/v1/login",
                    "kind" => "SPAN_KIND_SERVER",
                    "startTimeUnixNano" => now_nano.to_s,
                    "endTimeUnixNano" => (now_nano + 250_000_000).to_s, # 250ms duration
                    "status" => { "code" => "STATUS_CODE_OK" },
                    "attributes" => [
                      { "key" => "http.method", "value" => { "stringValue" => "POST" } }
                    ]
                  }
                ]
              }
            ]
          }
        ]
      }

      headers = {
        "CONTENT_TYPE" => "application/json",
        "HTTP_AUTHORIZATION" => "Bearer #{raw_token}"
      }

      post "/v1/traces", params: payload.to_json, headers: headers
      expect(response).to have_http_status(:ok)

      span = OtelSpan.last
      expect(span).not_to be_nil
      expect(span.name).to eq("POST /api/v1/login")
      expect(span.service_name).to eq("auth-service")
      expect(span.duration_ms).to be >= 200
    end
  end

  describe "3. Automated Error Fingerprinting & Deduplication" do
    it "groups duplicate exceptions under a single OtelExceptionIssue" do
      f1 = Otel::ExceptionFingerprinterActor.call(
        exception_type: "ActiveRecord::RecordNotFound",
        exception_message: "Couldn't find User with 'id'=42",
        stacktrace: "app/controllers/users_controller.rb:10:in `show'",
        service_name: "api-backend",
        team: team
      ).fingerprint

      f2 = Otel::ExceptionFingerprinterActor.call(
        exception_type: "ActiveRecord::RecordNotFound",
        exception_message: "Couldn't find User with 'id'=42",
        stacktrace: "app/controllers/users_controller.rb:10:in `show'",
        service_name: "api-backend",
        team: team
      ).fingerprint

      expect(f1).to eq(f2)
      issue = OtelExceptionIssue.find_by(fingerprint: f1)
      expect(issue.occurrences_count).to eq(2)
    end
  end

  describe "4. Deep Trace-to-Incident Correlation" do
    it "automatically correlates runtime error spans to open outage incidents" do
      incident = Incident.create!(
        title: "API Outage Incident",
        status: "investigating",
        severity: "critical",
        started_at: 10.minutes.ago
      )

      span = OtelSpan.create!(
        trace_id: "correlate1234567890",
        span_id: "span123",
        name: "Database::ConnectionTimeout",
        service_name: "core-db",
        start_time: 5.minutes.ago,
        end_time: 5.minutes.ago + 0.5,
        status_code: "ERROR",
        exception_type: "PG::ConnectionBad",
        exception_message: "FATAL: remaining connection slots are reserved"
      )

      Otel::CorrelateTraceToIncidentActor.call(span: span, team: team)

      expect(incident.otel_spans.reload).to include(span)
    end
  end

  describe "5. Logs Explorer View (GET /logs)" do
    it "renders the log stream and exception clusters" do
      get "/logs"
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("OpenTelemetry Log Stream")
    end
  end
end
