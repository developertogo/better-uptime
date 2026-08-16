# frozen_string_literal: true

module Api
  module V1
    class BaseController < ActionController::API
      include Pagy::Backend
      
      require_dependency Rails.root.join("app/serializers/incident_timeline_serializer.rb").to_s rescue nil
      require_dependency Rails.root.join("app/serializers/incident_serializer.rb").to_s rescue nil
      require_dependency Rails.root.join("app/serializers/uptime_monitor_serializer.rb").to_s rescue nil

      before_action :authenticate_api_request!

      rescue_from ActiveRecord::RecordNotFound, with: :render_not_found
      rescue_from ActionController::ParameterMissing, with: :render_bad_request

      private

      def authenticate_api_request!
        header = request.headers["Authorization"]
        token = header&.split(" ")&.last
        @authenticated_team = ApiKey.authenticate(token)

        unless @authenticated_team
          render json: { errors: [{ status: "401", title: "Unauthorized", detail: "Valid Bearer token required" }] }, status: :unauthorized
        end
      end

      def render_not_found(exception)
        render json: { errors: [{ status: "404", title: "Record Not Found", detail: exception.message }] }, status: :not_found
      end

      def render_bad_request(exception)
        render json: { errors: [{ status: "400", title: "Bad Request", detail: exception.message }] }, status: :bad_request
      end

      def jsonapi_meta(pagy_object)
        {
          current_page: pagy_object.page,
          total_pages: pagy_object.pages,
          total_count: pagy_object.count
        }
      end
    end
  end
end
