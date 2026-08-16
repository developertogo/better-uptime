# frozen_string_literal: true

class OtelExceptionIssue < ApplicationRecord
  include SoftDeletable

  belongs_to :team, optional: true

  validates :fingerprint, :exception_type, :title, presence: true
  validates :fingerprint, uniqueness: true

  scope :unresolved, -> { where(status: "unresolved") }
  scope :recent, -> { order(last_seen_at: :desc) }
end
