# frozen_string_literal: true

class StatusPageComponent < ApplicationRecord
  include SoftDeletable
  belongs_to :status_page
  belongs_to :monitor, class_name: "UptimeMonitor", optional: true

  validates :name, presence: true
  validates :status, inclusion: { in: %w[operational degraded partial_outage major_outage] }
end
