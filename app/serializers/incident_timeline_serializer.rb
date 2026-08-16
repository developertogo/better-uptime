# frozen_string_literal: true

class IncidentTimelineSerializer
  include JSONAPI::Serializer

  set_type :incident_timeline
  attributes :author_name, :status, :comment, :created_at

  belongs_to :incident
end
