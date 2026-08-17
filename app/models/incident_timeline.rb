# frozen_string_literal: true

class IncidentTimeline < ApplicationRecord
  belongs_to :incident

  validates :author_name, presence: true, length: { maximum: 100 }
  validates :status, presence: true, inclusion: { in: %w[investigating identified monitoring resolved] }
  validates :comment, presence: true, length: { maximum: 2000 }

  before_validation :sanitize_inputs

  private

  def sanitize_inputs
    self.author_name = Security::InputSanitizer.sanitize_text(author_name) if author_name.present?
    self.comment = Security::InputSanitizer.sanitize_text(comment) if comment.present?
  end

  public
end
