# frozen_string_literal: true

require "rails_helper"

RSpec.describe UptimeMonitor, type: :model do
  describe "validations" do
    it "is valid with valid attributes" do
      monitor = described_class.new(
        name: "Production Gateway",
        url: "https://api.example.com",
        monitor_type: "http",
        check_frequency_seconds: 60,
        timeout_seconds: 10,
        status: "up"
      )
      expect(monitor).to be_valid
    end

    it "requires a name" do
      monitor = described_class.new(name: nil, url: "https://example.com")
      expect(monitor).not_to be_valid
      expect(monitor.errors[:name]).to include("can't be blank")
    end

    it "requires a url" do
      monitor = described_class.new(name: "Test Check", url: nil)
      expect(monitor).not_to be_valid
      expect(monitor.errors[:url]).to include("can't be blank")
    end

    it "restricts monitor_type to allowed types" do
      monitor = described_class.new(name: "Test", url: "https://example.com", monitor_type: "invalid_type")
      expect(monitor).not_to be_valid
      expect(monitor.errors[:monitor_type]).to be_present
    end

    it "restricts status to allowed states" do
      monitor = described_class.new(name: "Test", url: "https://example.com", status: "invalid_status")
      expect(monitor).not_to be_valid
      expect(monitor.errors[:status]).to be_present
    end

    it "enforces minimum 10s check frequency" do
      monitor = described_class.new(name: "Test", url: "https://example.com", check_frequency_seconds: 5)
      expect(monitor).not_to be_valid
      expect(monitor.errors[:check_frequency_seconds]).to include("must be greater than or equal to 10")
    end
  end

  describe "scopes" do
    it "filters active vs paused monitors" do
      active_mon = described_class.create!(name: "Active 1", url: "https://a.com", status: "up")
      paused_mon = described_class.create!(name: "Paused 1", url: "https://p.com", status: "paused")

      expect(described_class.active).to include(active_mon)
      expect(described_class.active).not_to include(paused_mon)
    end
  end
end
