# frozen_string_literal: true

class UptimeMonitor < ApplicationRecord
  include SoftDeletable
  self.table_name = "monitors"

  has_many :incidents, foreign_key: :monitor_id, dependent: :destroy
  has_many :status_page_components, foreign_key: :monitor_id, dependent: :nullify

  validates :name, presence: true, length: { maximum: 120 }
  validates :url, presence: true, length: { maximum: 2048 }
  validates :monitor_type, inclusion: { in: %w[http ping port ssl dns heartbeat] }
  validates :status, inclusion: { in: %w[up down degraded paused] }
  validates :check_frequency_seconds, numericality: { greater_than_or_equal_to: 10 }

  validate :validate_url_format_and_safety
  before_validation :sanitize_inputs

  private

  def sanitize_inputs
    self.name = ::Security::InputSanitizer.sanitize_text(name) if name.present?
  end

  def validate_url_format_and_safety
    return if url.blank?

    case monitor_type
    when "http", "ssl"
      unless ::Security::InputSanitizer.valid_http_url?(url)
        errors.add(:url, "is an invalid entry")
      end
      if ::Security::InputSanitizer.contains_xss?(url)
        errors.add(:url, "is an invalid entry")
      end
    when "ping", "port", "dns"
      unless ::Security::InputSanitizer.valid_hostname?(url)
        errors.add(:url, "is an invalid entry")
      end
    end
  end

  public

  scope :active, -> { where.not(status: "paused") }
  scope :due_for_check, -> {
    where("last_checked_at IS NULL OR last_checked_at <= datetime('now', '-' || check_frequency_seconds || ' seconds')")
  }

  def up?
    status == "up"
  end

  def down?
    status == "down"
  end

  def degraded?
    status == "degraded"
  end

  def paused?
    status == "paused"
  end
end
