# frozen_string_literal: true

module SoftDeletable
  extend ActiveSupport::Concern

  included do
    scope :kept, -> { where(deleted_at: nil) }
    scope :discarded, -> { where.not(deleted_at: nil) }
    default_scope { kept }
  end

  def soft_delete!
    self.deleted_at = Time.current
    update_columns(deleted_at: deleted_at, updated_at: Time.current)
  end

  def restore!
    self.deleted_at = nil
    update_columns(deleted_at: nil, updated_at: Time.current)
  end

  def deleted?
    deleted_at.present?
  end
end
