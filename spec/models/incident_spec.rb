# frozen_string_literal: true

require "rails_helper"

RSpec.describe Incident, type: :model do
  let(:monitor) { UptimeMonitor.create!(name: "API Monitor", url: "https://example.com") }

  describe "validations" do
    it "is valid with valid attributes" do
      incident = described_class.new(
        monitor: monitor,
        title: "High Latency Detected",
        status: "investigating",
        severity: "major",
        started_at: Time.current
      )
      expect(incident).to be_valid
    end

    it "requires a title" do
      incident = described_class.new(title: nil)
      expect(incident).not_to be_valid
      expect(incident.errors[:title]).to include("can't be blank")
    end

    it "validates allowed status and severity" do
      incident = described_class.new(status: "bogus", severity: "extreme")
      expect(incident).not_to be_valid
      expect(incident.errors[:status]).to be_present
      expect(incident.errors[:severity]).to be_present
    end
  end

  describe "state management" do
    it "correctly identifies open vs resolved incidents" do
      open_inc = described_class.create!(title: "Outage", status: "investigating", started_at: Time.current)
      resolved_inc = described_class.create!(title: "Fixed", status: "resolved", started_at: 1.hour.ago, resolved_at: Time.current)

      expect(described_class.open).to include(open_inc)
      expect(described_class.open).not_to include(resolved_inc)
      expect(open_inc.open?).to be true
      expect(resolved_inc.open?).to be false
    end
  end
end
