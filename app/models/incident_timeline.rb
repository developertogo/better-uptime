# frozen_string_literal: true

class IncidentTimeline < ApplicationRecord
  belongs_to :incident

  validates :author_name, presence: true
  validates :status, presence: true
  validates :comment, presence: true
end
