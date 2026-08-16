# frozen_string_literal: true

class OtelLog < ApplicationRecord
  include SoftDeletable

  belongs_to :team, optional: true

  validates :timestamp, :body, presence: true

  scope :recent, -> { order(timestamp: :desc) }
  scope :errors_only, -> { where("severity_number >= 17 OR exception_type IS NOT NULL") }

  def error?
    severity_number >= 17 || exception_type.present?
  end

  def warn?
    severity_number >= 13 && severity_number < 17
  end
end
