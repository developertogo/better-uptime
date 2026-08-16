# frozen_string_literal: true

module Api
  module V1
    class TelemetryController < BaseController
      def ingest_metrics
        records = params[:metrics] || []
        Storage::TimeSeriesStore.insert_metrics(records)
        render json: { data: { status: "success", ingested_count: records.length } }, status: :accepted
      end

      def ingest_logs
        records = params[:logs] || []
        Storage::TimeSeriesStore.insert_logs(records)
        render json: { data: { status: "success", ingested_count: records.length } }, status: :accepted
      end
    end
  end
end
