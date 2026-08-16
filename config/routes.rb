Rails.application.routes.draw do
  get "/api/docs", to: "docs#index"
  get "/search", to: "search#index"

  # Standard OpenTelemetry (OTel) OTLP HTTP Ingestion Endpoints (POST /v1/logs, /v1/traces, /v1/metrics)
  scope :v1, as: :otel_v1 do
    post "logs", to: "otel/ingestion#logs"
    post "traces", to: "otel/ingestion#traces"
    post "metrics", to: "otel/ingestion#metrics"
  end

  # Fallback for browser GET requests to /v1/logs or /v1/traces -> redirect to UI explorer
  get "/v1/logs", to: redirect("/logs")
  get "/v1/traces", to: redirect("/logs")

  # Logs & Exceptions Explorer UI (GET /logs)
  resources :logs, only: [:index, :show]

  root "monitors#index"

  resources :monitors
  resources :incidents do
    member do
      patch :update_status
    end
  end
  resources :on_call, only: [:index, :create, :destroy], path: "on-call"
  resources :heartbeats, only: [:index] do
    collection do
      get "ping/:token", to: "heartbeats#ping"
    end
  end
  resources :status_pages, path: "status-pages"
  resources :reporting, only: [:index]

  # Settings Subsystem (10 Submenus matching UI references)
  scope :settings, as: :settings do
    get "/", to: redirect("/settings/account")
    get "account", to: "settings#account"
    patch "account", to: "settings#update_account"
    get "security", to: "settings#security"
    patch "security", to: "settings#update_security"
    get "look-n-feel", to: "settings#look_and_feel", as: :look_and_feel
    patch "look-n-feel", to: "settings#update_look_and_feel"
    get "push-notifications", to: "settings#alerts", as: :alerts
    patch "push-notifications", to: "settings#update_alerts"
    get "organization/edit", to: "settings#organization", as: :organization
    patch "organization", to: "settings#update_organization"
    get "teams", to: "settings#teams"
    post "teams/invite", to: "settings#invite_team_member", as: :invite_team_member
    delete "teams/:id", to: "settings#destroy_team_member", as: :destroy_team_member
    get "usage", to: "settings#usage"
    get "billing", to: "settings#billing"
    post "billing/plan", to: "settings#update_plan", as: :update_billing_plan
    get "sso", to: "settings#single_sign_on"
    patch "sso", to: "settings#update_sso"
    get "global-api-tokens", to: "settings#api_tokens", as: :api_tokens
    post "global-api-tokens", to: "settings#create_api_token"
    delete "global-api-tokens/:id", to: "settings#destroy_api_token", as: :destroy_api_token
  end

  # REST API V1 (JSON:API Standard)
  namespace :api do
    namespace :v1 do
      resources :monitors, only: [:index, :show, :create, :destroy]
      resources :incidents, only: [:index, :show]
      post "telemetry/metrics", to: "telemetry#ingest_metrics"
      post "telemetry/logs", to: "telemetry#ingest_logs"
    end
  end
end
