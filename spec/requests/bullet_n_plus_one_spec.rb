# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Bullet N+1 Query Prevention", type: :request do
  it "loads monitors and incidents without triggering N+1 query warnings" do
    3.times do |i|
      mon = UptimeMonitor.create!(name: "Service #{i}", url: "https://svc#{i}.com")
      Incident.create!(monitor: mon, title: "Outage #{i}", status: "investigating", started_at: Time.current)
    end

    expect {
      get "/incidents"
      expect(response).to have_http_status(:ok)
    }.not_to raise_error
  end
end
