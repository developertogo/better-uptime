# frozen_string_literal: true

class LogsController < ApplicationController
  def index
    @level = params[:level].presence || "all"
    @query = params[:q].to_s.strip

    # Auto-seed sample OTel logs & traces if empty
    if OtelLog.none?
      seed_demo_otel_records
    end

    scope = OtelLog.all.order(timestamp: :desc)
    
    if @level == "error"
      scope = scope.errors_only
    elsif @level == "warn"
      scope = scope.where(severity_number: 13..16)
    elsif @level == "info"
      scope = scope.where(severity_number: 9..12)
    end

    if @query.present?
      scope = scope.where("body LIKE ? OR exception_type LIKE ? OR service_name LIKE ?", "%#{@query}%", "%#{@query}%", "%#{@query}%")
    end

    @logs = scope.limit(50)
    @exception_issues = OtelExceptionIssue.recent.limit(5)
  end

  def show
    @log = OtelLog.find(params[:id])
    @related_spans = @log.trace_id.present? ? OtelSpan.where(trace_id: @log.trace_id) : []
  end

  private

  def seed_demo_otel_records
    now = Time.current

    # 1. Healthy info log
    OtelLog.create!(
      timestamp: now - 5.minutes,
      severity_number: 9,
      severity_text: "INFO",
      body: "GET /api/v1/checkout 200 OK (latency: 42ms)",
      service_name: "billing-service",
      attributes_json: { "http.status_code" => 200, "http.method" => "GET", "client.ip" => "192.168.1.10" }
    )

    # 2. Critical Stripe exception
    fprint_res = Otel::ExceptionFingerprinterActor.call(
      exception_type: "Stripe::CardError",
      exception_message: "Your card was declined: insufficient_funds",
      stacktrace: "app/services/checkout_service.rb:42:in `process_charge'\napp/controllers/checkout_controller.rb:18:in `create'",
      service_name: "billing-service"
    )
    fprint = fprint_res.fingerprint

    log2 = OtelLog.create!(
      timestamp: now - 2.minutes,
      severity_number: 17,
      severity_text: "ERROR",
      body: "Stripe::CardError: Your card was declined: insufficient_funds",
      service_name: "billing-service",
      trace_id: "4bf92f3577b34da6a3ce929d0e0e4736",
      span_id: "00f067aa0ba902b7",
      exception_type: "Stripe::CardError",
      exception_message: "Your card was declined: insufficient_funds",
      exception_stacktrace: "app/services/checkout_service.rb:42:in `process_charge'\napp/controllers/checkout_controller.rb:18:in `create'",
      fingerprint: fprint,
      attributes_json: { "user.id" => "usr_9988", "amount_cents" => 4900 }
    )

    # 3. Create matching span
    span = OtelSpan.create!(
      trace_id: "4bf92f3577b34da6a3ce929d0e0e4736",
      span_id: "00f067aa0ba902b7",
      name: "Stripe::Charge.create",
      kind: "SPAN_KIND_CLIENT",
      service_name: "billing-service",
      start_time: now - 2.minutes,
      end_time: now - 2.minutes + 0.35,
      duration_ms: 350,
      status_code: "ERROR",
      status_message: "Card declined",
      exception_type: "Stripe::CardError",
      exception_message: "Your card was declined: insufficient_funds",
      exception_stacktrace: "app/services/checkout_service.rb:42:in `process_charge'",
      fingerprint: fprint
    )

    # Correlate with any open incident
    Otel::CorrelateTraceToIncidentActor.call(span: span)
  end
end
