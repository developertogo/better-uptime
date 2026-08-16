# frozen_string_literal: true

require_relative "../../../serializers/incident_timeline_serializer"
require_relative "../../../serializers/incident_serializer"
require_relative "../../../serializers/uptime_monitor_serializer"

module Api
  module V1
    class MonitorsController < BaseController
      def index
        pagy, monitors = pagy(UptimeMonitor.all.order(created_at: :desc))
        render json: ::UptimeMonitorSerializer.new(monitors, meta: jsonapi_meta(pagy)).serializable_hash
      end

      def show
        monitor = UptimeMonitor.find(params[:id])
        render json: ::UptimeMonitorSerializer.new(monitor, include: [:incidents]).serializable_hash
      end

      def create
        result = Monitors::CreateActor.result(params: monitor_params.to_h)

        if result.success?
          Monitors::ExecuteProbeActor.call(monitor: result.monitor)
          render json: ::UptimeMonitorSerializer.new(result.monitor).serializable_hash, status: :created
        else
          render json: { errors: [{ status: "422", title: "Unprocessable Entity", detail: result.error }] }, status: :unprocessable_entity
        end
      end

      def destroy
        monitor = UptimeMonitor.find(params[:id])
        monitor.soft_delete!
        head :no_content
      end

      private

      def monitor_params
        params.require(:data).require(:attributes).permit(
          :name, :url, :monitor_type, :check_frequency_seconds, :timeout_seconds, :expected_status_code, :request_method
        )
      end
    end
  end
end
