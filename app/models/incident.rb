# frozen_string_literal: true

class Incident < ApplicationRecord
  include SoftDeletable
  belongs_to :monitor, class_name: "UptimeMonitor", optional: true
  has_many :incident_timelines, dependent: :destroy
  has_many :incident_otel_correlations, dependent: :destroy
  has_many :otel_spans, through: :incident_otel_correlations

  validates :title, presence: true
  validates :status, inclusion: { in: %w[investigating identified monitoring resolved] }
  validates :severity, inclusion: { in: %w[critical major minor] }
  validates :started_at, presence: true

  scope :open, -> { where.not(status: "resolved") }
  scope :resolved, -> { where(status: "resolved") }

  def open?
    status != "resolved"
  end
end
