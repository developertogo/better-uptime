# frozen_string_literal: true

class HeartbeatsController < ApplicationController
  def index
    @heartbeats = [
      { id: 1, name: "Postgres Daily Backup Job", token: "hb_bak_99a82e1", period: "Every 24 hours", grace: "30 minutes", status: "up", last_ping: 4.hours.ago },
      { id: 2, name: "Billing Invoice Reconciliation", token: "hb_bill_77d10c", period: "Every 1 hour", grace: "10 minutes", status: "up", last_ping: 18.minutes.ago }
    ]
  end

  def ping
    token = params[:token]
    # Record ping in cache / timeseries
    Storage::CacheStore.write("heartbeat:#{token}", Time.current, expires_in: 48.hours)
    render plain: "OK", status: :ok
  end
end
