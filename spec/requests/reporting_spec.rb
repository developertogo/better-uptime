# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Reporting Dashboard", type: :request do
  describe "GET /reporting" do
    it "renders the overview page with default 30d range" do
      get reporting_index_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Total Incidents")
      expect(response.body).to include("Mean Time To Resolve")
      expect(response.body).to include("Incident Frequency Over Time")
    end

    it "handles different time ranges and granularities" do
      get reporting_index_path(range: "24h", granularity: "hour")
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Showing by hour")

      get reporting_index_path(range: "7d", granularity: "day")
      expect(response).to have_http_status(:ok)

      get reporting_index_path(range: "90d", granularity: "week")
      expect(response).to have_http_status(:ok)

      get reporting_index_path(range: "90d", granularity: "month")
      expect(response).to have_http_status(:ok)
    end
  end
end
