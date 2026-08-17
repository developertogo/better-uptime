# frozen_string_literal: true

class SearchController < ApplicationController
  def index
    raw_query = params[:q].to_s.strip[0..150]
    query = ActionController::Base.helpers.strip_tags(raw_query).strip

    if query.blank?
      render json: { monitors: [], incidents: [], status_pages: [] }
      return
    end

    monitors = UptimeMonitor.where("name LIKE ? OR url LIKE ?", "%#{query}%", "%#{query}%").limit(5).map do |m|
      { id: m.id, name: m.name, url: m.url, path: monitor_path(m), type: "Monitor", status: m.status }
    end

    incidents = Incident.where("title LIKE ? OR root_cause LIKE ?", "%#{query}%", "%#{query}%").limit(5).map do |i|
      { id: i.id, name: i.title, url: i.monitor&.name || "Incident", path: incident_path(i), type: "Incident", status: i.status }
    end

    status_pages = StatusPage.where("name LIKE ? OR subdomain LIKE ?", "%#{query}%", "%#{query}%").limit(5).map do |sp|
      { id: sp.id, name: sp.name, url: "https://#{sp.subdomain}.betteruptime.com", path: status_page_path(sp), type: "Status Page", status: "live" }
    end

    render json: {
      monitors: monitors,
      incidents: incidents,
      status_pages: status_pages
    }
  end
end
