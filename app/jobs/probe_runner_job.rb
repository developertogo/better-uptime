# frozen_string_literal: true

class ProbeRunnerJob < ApplicationJob
  queue_as :default

  def perform(batch_size: 50)
    # Find all active monitors due for a probe check
    due_monitors = UptimeMonitor.active.due_for_check.limit(batch_size)
    return if due_monitors.empty?

    # Concurrent batch probe execution using Concurrent::Promises
    futures = due_monitors.map do |monitor|
      Concurrent::Promises.future do
        Monitors::ExecuteProbeActor.call(monitor: monitor)
      end
    end

    Concurrent::Promises.zip(*futures).value!
  end
end
