# frozen_string_literal: true

require "rails_helper"

RSpec.describe Monitors::CreateActor do
  it "successfully creates a valid uptime monitor" do
    result = described_class.result(params: {
      name: "Payment API",
      url: "https://payments.example.com/health",
      check_frequency_seconds: 30,
      timeout_seconds: 5
    })

    expect(result.success?).to be true
    expect(result.monitor).to be_persisted
    expect(result.monitor.name).to eq("Payment API")
    expect(result.monitor.check_frequency_seconds).to eq(30)
  end

  it "fails gracefully with validation errors when input is invalid" do
    result = described_class.result(params: { name: "", url: "" })

    expect(result.failure?).to be true
    expect(result.error).to be_present
  end
end
