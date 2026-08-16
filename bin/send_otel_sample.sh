#!/usr/bin/env bash
# =============================================================================
# Helper script to send sample OpenTelemetry (OTel) Logs and Traces
# =============================================================================

set -e

HOST="http://localhost:3000"

echo "📡 1. Sending OTel Error Log to $HOST/v1/logs..."
curl -s -X POST "$HOST/v1/logs" \
  -H "Content-Type: application/json" \
  -d '{
    "resourceLogs": [
      {
        "resource": {
          "attributes": [
            { "key": "service.name", "value": { "stringValue": "checkout-api" } }
          ]
        },
        "scopeLogs": [
          {
            "logRecords": [
              {
                "timeUnixNano": "'$(date +%s%N)'",
                "severityNumber": 17,
                "severityText": "ERROR",
                "body": { "stringValue": "PaymentGateway::TimeoutError: Connection timed out to processor" },
                "traceId": "9b1deb4d8b7d4a2b91d5218d6e3c8801",
                "spanId": "4c8f12a6e9d01b23",
                "attributes": [
                  { "key": "exception.type", "value": { "stringValue": "PaymentGateway::TimeoutError" } },
                  { "key": "exception.message", "value": { "stringValue": "Connection timed out to processor" } },
                  { "key": "exception.stacktrace", "value": { "stringValue": "app/services/payment_gateway.rb:18:in charge\napp/controllers/checkout_controller.rb:33:in create" } }
                ]
              }
            ]
          }
        ]
      }
    ]
  }'
echo ""

echo "📡 2. Sending OTel Trace Span to $HOST/v1/traces..."
curl -s -X POST "$HOST/v1/traces" \
  -H "Content-Type: application/json" \
  -d '{
    "resourceSpans": [
      {
        "resource": {
          "attributes": [
            { "key": "service.name", "value": { "stringValue": "checkout-api" } }
          ]
        },
        "scopeSpans": [
          {
            "spans": [
              {
                "traceId": "9b1deb4d8b7d4a2b91d5218d6e3c8801",
                "spanId": "4c8f12a6e9d01b23",
                "name": "POST /api/v1/checkout",
                "kind": "SPAN_KIND_SERVER",
                "startTimeUnixNano": "'$(date +%s%N)'",
                "endTimeUnixNano": "'$(date +%s%N)'",
                "status": { "code": "STATUS_CODE_ERROR" },
                "attributes": [
                  { "key": "http.method", "value": { "stringValue": "POST" } },
                  { "key": "http.status_code", "value": { "intValue": 500 } },
                  { "key": "exception.type", "value": { "stringValue": "PaymentGateway::TimeoutError" } },
                  { "key": "exception.message", "value": { "stringValue": "Connection timed out to processor" } },
                  { "key": "exception.stacktrace", "value": { "stringValue": "app/services/payment_gateway.rb:18:in charge" } }
                ]
              }
            ]
          }
        ]
      }
    ]
  }'
echo ""

echo "✅ Telemetry dispatched! Check the logs at $HOST/logs"
