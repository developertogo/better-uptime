# frozen_string_literal: true

module Otel
  class IngestionController < ActionController::API
    before_action :authenticate_bearer_token!

    # POST /v1/logs (Standard OpenTelemetry Logs Ingestion)
    def logs
      payload = parse_json_payload
      result = Otel::IngestPayloadActor.call(params: payload, team: @current_team, payload_type: :logs)
      render json: { partialSuccess: {}, ingestedCount: result.ingested.size }, status: :ok
    rescue StandardError => e
      render json: { error: e.message }, status: :bad_request
    end

    # POST /v1/traces (Standard OpenTelemetry Traces Ingestion)
    def traces
      payload = parse_json_payload
      result = Otel::IngestPayloadActor.call(params: payload, team: @current_team, payload_type: :traces)
      render json: { partialSuccess: {}, ingestedCount: result.ingested.size }, status: :ok
    rescue StandardError => e
      render json: { error: e.message }, status: :bad_request
    end

    # POST /v1/metrics (Standard OpenTelemetry Metrics Ingestion)
    def metrics
      render json: { partialSuccess: {} }, status: :ok
    end

    private

    def authenticate_bearer_token!
      auth_header = request.headers["Authorization"]
      token = auth_header&.start_with?("Bearer ") ? auth_header.split(" ").last : nil

      if token.present?
        digest = Digest::SHA256.hexdigest(token)
        api_key = ApiKey.find_by(token_digest: digest)
        if api_key
          api_key.touch_usage!
          @current_team = api_key.team
          return
        end
      end

      # Fallback for local demo team if no key provided
      @current_team = Team.first
    end

    def parse_json_payload
      raw = request.raw_post
      if raw.present?
        return JSON.parse(raw)
      end

      if params[:resourceLogs].present? || params[:resourceSpans].present?
        return params.to_unsafe_h
      end

      {}
    rescue JSON::ParserError
      params.respond_to?(:to_unsafe_h) ? params.to_unsafe_h : {}
    end
  end
end
