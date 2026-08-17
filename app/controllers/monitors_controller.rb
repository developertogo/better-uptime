# frozen_string_literal: true

class MonitorsController < ApplicationController
  def index
    @current_type = params[:type].presence || "all"
    @all_monitors = UptimeMonitor.all.order(created_at: :desc)
    
    # Auto-seed initial demo monitors if database is fresh
    if @all_monitors.empty?
      UptimeMonitor.create!(name: "Production API Gateway", url: "https://api.github.com", monitor_type: "http", status: "up", current_response_time_ms: 142, uptime_percent_90d: 99.98)
      UptimeMonitor.create!(name: "Web Application Frontend", url: "https://betterstack.com", monitor_type: "http", status: "up", current_response_time_ms: 89, uptime_percent_90d: 100.0)
      UptimeMonitor.create!(name: "Telemetry Ingestion Pipeline", url: "https://httpbin.org/status/200", monitor_type: "http", status: "up", current_response_time_ms: 215, uptime_percent_90d: 99.95)
      @all_monitors = UptimeMonitor.all.order(created_at: :desc)
    end

    @monitors = if @current_type == "all"
                  @all_monitors
                else
                  @all_monitors.where(monitor_type: @current_type)
                end
  end

  def show
    @monitor = UptimeMonitor.find(params[:id])
    @ping_results = Storage::TimeSeriesStore.query_ping_results(
      monitor_id: @monitor.id,
      from: 24.hours.ago,
      to: Time.current
    )
  end

  def new
    @monitor = UptimeMonitor.new(check_frequency_seconds: 60, timeout_seconds: 10, monitor_type: "http")
  end

  def create
    result = Monitors::CreateActor.result(params: monitor_params.to_h)

    if result.success?
      # Run initial probe check immediately
      Monitors::ExecuteProbeActor.call(monitor: result.monitor)
      redirect_to monitors_path, notice: "Monitor was successfully created."
    else
      @monitor = result.monitor || UptimeMonitor.new(monitor_params)
      @monitor.valid? if @monitor.errors.empty?
      flash.now[:alert] = result.error.presence || @monitor.errors.full_messages.to_sentence
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @monitor = UptimeMonitor.find(params[:id])
  end

  def update
    @monitor = UptimeMonitor.find(params[:id])
    if @monitor.update(monitor_params)
      redirect_to monitor_path(@monitor), notice: "Monitor was successfully updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @monitor = UptimeMonitor.find(params[:id])
    @monitor.soft_delete!
    redirect_to monitors_path, notice: "Monitor was successfully removed.", status: :see_other
  end

  private

  def monitor_params
    params.require(:uptime_monitor).permit(:name, :url, :monitor_type, :check_frequency_seconds, :timeout_seconds, :expected_status_code, :request_method)
  end
end
