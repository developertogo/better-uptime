# frozen_string_literal: true

class Incident < ApplicationRecord
  include SoftDeletable
  belongs_to :monitor, class_name: "UptimeMonitor", optional: true
  has_many :incident_timelines, dependent: :destroy
  has_many :incident_otel_correlations, dependent: :destroy
  has_many :otel_spans, through: :incident_otel_correlations

  validates :title, presence: true, length: { maximum: 200 }
  validates :root_cause, length: { maximum: 1000 }, allow_blank: true
  validates :status, inclusion: { in: %w[investigating identified monitoring resolved] }
  validates :severity, inclusion: { in: %w[critical major minor] }
  validates :started_at, presence: true

  before_validation :sanitize_inputs

  private

  def sanitize_inputs
    self.title = ::Security::InputSanitizer.sanitize_text(title) if title.present?
    self.root_cause = ::Security::InputSanitizer.sanitize_text(root_cause) if root_cause.present?
  end

  public

  scope :open, -> { where.not(status: "resolved") }
  scope :resolved, -> { where(status: "resolved") }

  def open?
    status != "resolved"
  end
end
