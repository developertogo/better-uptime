# frozen_string_literal: true

class OnCallController < ApplicationController
  def index
    @schedules = OnCallSchedule.all.order(created_at: :desc)
    if @schedules.empty?
      OnCallSchedule.create!(name: "Primary SRE On-Call", time_zone: "America/New_York", rotation_type: "weekly")
      OnCallSchedule.create!(name: "Secondary Escalation", time_zone: "Europe/London", rotation_type: "daily")
      @schedules = OnCallSchedule.all.order(created_at: :desc)
    end
  end

  def create
    @schedule = OnCallSchedule.new(schedule_params)
    if @schedule.save
      redirect_to on_call_index_path, notice: "On-call schedule created successfully."
    else
      redirect_to on_call_index_path, alert: "Could not create schedule: #{@schedule.errors.full_messages.join(', ')}"
    end
  end

  def destroy
    @schedule = OnCallSchedule.find(params[:id])
    @schedule.soft_delete!
    redirect_to on_call_index_path, notice: "On-call schedule removed."
  end

  private

  def schedule_params
    params.require(:on_call_schedule).permit(:name, :time_zone, :rotation_type)
  end
end
