# frozen_string_literal: true

require "rails_helper"

RSpec.describe ProbeRunnerJob, type: :job do
  it "runs batch probe check on monitors that are due" do
    mon1 = UptimeMonitor.create!(name: "Check 1", url: "https://httpbin.org/status/200", last_checked_at: 10.minutes.ago)
    mon2 = UptimeMonitor.create!(name: "Check 2", url: "https://httpbin.org/status/200", last_checked_at: Time.current)

    expect(Monitors::ExecuteProbeActor).to receive(:call).with(monitor: mon1).once

    described_class.new.perform(batch_size: 10)
  end
end
