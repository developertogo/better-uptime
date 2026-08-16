# frozen_string_literal: true

require "rails_helper"
require "webmock/rspec"

RSpec.describe Monitors::ExecuteProbeActor do
  let(:monitor) do
    UptimeMonitor.create!(
      name: "Staging Health",
      url: "https://staging.example.com/health",
      monitor_type: "http",
      check_frequency_seconds: 60,
      expected_status_code: 200,
      status: "up"
    )
  end

  before do
    WebMock.disable_net_connect!(allow_localhost: true)
  end

  it "marks monitor UP and records response time when HTTP 200 is returned" do
    stub_request(:get, "https://staging.example.com/health")
      .to_return(status: 200, body: '{"status":"ok"}', headers: {})

    result = described_class.result(monitor: monitor)

    expect(result.success?).to be true
    expect(result.ping_result[:status]).to eq("up")
    expect(result.ping_result[:status_code]).to eq(200)

    monitor.reload
    expect(monitor.status).to eq("up")
    expect(monitor.incidents.open.count).to eq(0)
  end

  it "marks monitor DOWN and automatically opens an Incident when HTTP 500 is returned" do
    stub_request(:get, "https://staging.example.com/health")
      .to_return(status: 500, body: "Internal Server Error", headers: {})

    result = described_class.result(monitor: monitor)

    expect(result.success?).to be true
    expect(result.ping_result[:status]).to eq("down")

    monitor.reload
    expect(monitor.status).to eq("down")
    expect(monitor.incidents.open.count).to eq(1)

    open_incident = monitor.incidents.open.first
    expect(open_incident.title).to include("is DOWN")
    expect(open_incident.incident_timelines.count).to eq(1)
  end
end
