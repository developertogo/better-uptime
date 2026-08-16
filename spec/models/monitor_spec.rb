# frozen_string_literal: true

require "rails_helper"

RSpec.describe UptimeMonitor, type: :model do
  describe "validations" do
    it "is valid with valid attributes" do
      monitor = described_class.new(name: "API Health", url: "https://example.com", monitor_type: "http", check_frequency_seconds: 60)
      expect(monitor).to be_valid
    end

    it "is invalid without name or url" do
      expect(described_class.new(name: nil)).not_to be_valid
      expect(described_class.new(url: nil)).not_to be_valid
    end
  end

  describe "Actors" do
    it "creates a monitor via Monitors::CreateActor" do
      result = Monitors::CreateActor.result(params: { name: "Test Check", url: "https://httpbin.org/status/200" })
      expect(result.success?).to be true
      expect(result.monitor).to be_persisted
    end
  end
end
