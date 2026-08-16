# frozen_string_literal: true

require_relative "../../../serializers/incident_timeline_serializer"
require_relative "../../../serializers/incident_serializer"
require_relative "../../../serializers/uptime_monitor_serializer"

module Api
  module V1
    class IncidentsController < BaseController
      def index
        pagy, incidents = pagy(Incident.includes(:monitor).order(started_at: :desc))
        render json: ::IncidentSerializer.new(incidents, include: [:monitor], meta: jsonapi_meta(pagy)).serializable_hash
      end

      def show
        incident = Incident.includes(:monitor, :incident_timelines).find(params[:id])
        render json: ::IncidentSerializer.new(incident, include: [:monitor, :incident_timelines]).serializable_hash
      end
    end
  end
end
