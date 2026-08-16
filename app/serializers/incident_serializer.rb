# frozen_string_literal: true

class IncidentSerializer
  include JSONAPI::Serializer

  set_type :incident
  attributes :title, :status, :severity, :root_cause,
             :started_at, :acknowledged_at, :resolved_at, :created_at

  belongs_to :monitor, serializer: :uptime_monitor
  has_many :incident_timelines
end
