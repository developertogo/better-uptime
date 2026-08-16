# frozen_string_literal: true

class StatusPagesController < ApplicationController
  def index
    @status_pages = StatusPage.all

    if @status_pages.empty?
      sp = StatusPage.create!(
        name: "Acme Inc Public Status",
        subdomain: "acme",
        headline: "All Systems Operational"
      )
      UptimeMonitor.all.each_with_index do |mon, idx|
        sp.status_page_components.create!(
          name: mon.name,
          monitor: mon,
          status: "operational",
          position: idx
        )
      end
      @status_pages = StatusPage.all
    end
  end

  def show
    @status_page = StatusPage.includes(:status_page_components).find_by(id: params[:id])
    if @status_page.nil?
      redirect_to status_pages_path, alert: "Status page not found." and return
    end
    @components = @status_page.status_page_components
    @recent_incidents = Incident.order(started_at: :desc).limit(5)
  end

  def new
    @status_page = StatusPage.new(headline: "All Systems Operational", is_public: true)
  end

  def create
    @status_page = StatusPage.new(status_page_params)
    if @status_page.save
      redirect_to status_page_path(@status_page), notice: "Status page created successfully."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @status_page = StatusPage.find(params[:id])
  end

  def update
    @status_page = StatusPage.find(params[:id])
    if @status_page.update(status_page_params)
      redirect_to status_page_path(@status_page), notice: "Status page updated successfully."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @status_page = StatusPage.find(params[:id])
    @status_page.soft_delete!
    redirect_to status_pages_path, notice: "Status page was successfully removed."
  end

  private

  def status_page_params
    params.require(:status_page).permit(:name, :subdomain, :custom_domain, :headline, :is_public)
  end
end
