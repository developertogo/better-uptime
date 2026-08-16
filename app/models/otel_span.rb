# frozen_string_literal: true

class OtelSpan < ApplicationRecord
  include SoftDeletable

  belongs_to :team, optional: true
  has_many :incident_otel_correlations, dependent: :destroy
  has_many :incidents, through: :incident_otel_correlations

  validates :trace_id, :span_id, :name, :start_time, :end_time, presence: true

  scope :recent, -> { order(start_time: :desc) }
  scope :errors, -> { where(status_code: "ERROR").or(where.not(exception_type: nil)) }

  def duration_in_seconds
    (duration_ms.to_f / 1000.0).round(4)
  end
end
