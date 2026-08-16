# frozen_string_literal: true

class IncidentsController < ApplicationController
  def index
    @incidents = Incident.includes(:monitor).order(started_at: :desc)

    # Seed demo incidents if none exist
    if @incidents.empty?
      monitor = UptimeMonitor.first
      if monitor
        inc1 = Incident.create!(
          monitor: monitor,
          title: "Elevated Latency on #{monitor.name}",
          status: "investigating",
          severity: "critical",
          started_at: 15.minutes.ago,
          root_cause: "High upstream connection latency (> 1500ms)"
        )
        inc1.incident_timelines.create!(
          author_name: "Automated Probe",
          status: "investigating",
          comment: "Probe detected response times exceeding threshold (1850ms)."
        )

        inc2 = Incident.create!(
          monitor: monitor,
          title: "SSL Certificate Expiration Warning",
          status: "resolved",
          severity: "minor",
          started_at: 2.days.ago,
          resolved_at: 2.days.ago + 45.minutes,
          root_cause: "Certificate renewed successfully"
        )
        inc2.incident_timelines.create!(
          author_name: "CertBot Worker",
          status: "resolved",
          comment: "Let's Encrypt renewal executed cleanly."
        )
        @incidents = Incident.includes(:monitor).order(started_at: :desc)
      end
    end
  end

  def show
    @incident = Incident.includes(:monitor, :incident_timelines, :otel_spans).find(params[:id])
    @timelines = @incident.incident_timelines.order(created_at: :asc)
    @correlated_spans = @incident.otel_spans.recent
  end

  def update_status
    @incident = Incident.find(params[:id])
    new_status = params[:status]
    comment = params[:comment].presence || "Status changed to #{new_status.capitalize}"

    @incident.update!(
      status: new_status,
      resolved_at: (new_status == "resolved" ? Time.current : nil)
    )

    @incident.incident_timelines.create!(
      author_name: "Admin User",
      status: new_status,
      comment: comment
    )

    redirect_to incident_path(@incident), notice: "Incident updated to #{new_status.capitalize}."
  end

  def create
    @incident = Incident.new(incident_params)
    @incident.started_at = Time.current
    if @incident.save
      @incident.incident_timelines.create!(
        author_name: "Operations Team",
        status: @incident.status,
        comment: "Manual incident opened: #{@incident.title}"
      )
      redirect_to incident_path(@incident), notice: "Incident was successfully reported."
    else
      redirect_to incidents_path, alert: "Could not create incident: #{@incident.errors.full_messages.join(', ')}"
    end
  end

  def destroy
    @incident = Incident.find(params[:id])
    @incident.soft_delete!
    redirect_to incidents_path, notice: "Incident was successfully archived."
  end

  private

  def incident_params
    params.require(:incident).permit(:title, :monitor_id, :severity, :status, :root_cause)
  end
end
