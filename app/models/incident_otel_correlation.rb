# frozen_string_literal: true

class IncidentOtelCorrelation < ApplicationRecord
  include SoftDeletable

  belongs_to :incident
  belongs_to :otel_span, optional: true

  validates :trace_id, presence: true
end
