# BetterUptime Implementation Tasks

## Phase 1: Environment & App Foundation
- [x] Rails 8.0.x initialization with SQLite WAL mode
- [x] Setup Tailwind CSS, Turbo, Importmaps, and Vue.js 3
- [x] Master dark application layout shell (`app/views/layouts/application.html.erb`)

## Phase 2: Swappable Storage Adapters
- [x] `Storage::CacheStore` facade (`SQLiteAdapter` $\leftrightarrow$ `RedisAdapter`)
- [x] `Storage::TimeSeriesStore` facade (`SQLiteAdapter` with `insert_all` $\leftrightarrow$ `ClickhouseAdapter`)
- [x] Adapter RSpec specs (`spec/adapters/cache_store_spec.rb`, `spec/adapters/time_series_store_spec.rb`)

## Phase 3: Core Domain Models & Actors
- [x] `UptimeMonitor`, `Incident`, `IncidentTimeline`, `StatusPage`, `StatusPageComponent` models
- [x] `Monitors::CreateActor` & `Monitors::ExecuteProbeActor`
- [x] `jsonapi-serializer` serializers (`UptimeMonitorSerializer`, `IncidentSerializer`, `IncidentTimelineSerializer`)

## Phase 4: Core Web UI Modules
- [x] Monitors dashboard (`/monitors`, `/monitors/new`, `/monitors/:id`)
- [x] Incidents War Room (`/incidents`, `/incidents/:id`) with status state machine
- [x] Who's On-Call (`/on-call`)
- [x] Heartbeats (`/heartbeats`)
- [x] Public Status Pages (`/status-pages`, `/status-pages/:id`)

## Phase 5: Reporting Suite & SLA Analytics
- [x] Overview report (`/reporting`) matching `uptime_reporting.png`
- [x] KPI metrics: Total Incidents, Active Outages, MTTR, MTTA, and frequency histograms

## Phase 6: High-Throughput Batch Probe Worker
- [x] `ProbeRunnerJob` using `Concurrent::Promises` for concurrent multi-thread probe dispatching

## Phase 7: REST API & Interactive Swagger Docs
- [x] JSON:API v1.1 endpoints (`/api/v1/monitors`, `/api/v1/incidents`, `/api/v1/telemetry/*`)
- [x] Interactive OpenAPI 3.0 Swagger UI at `/api/docs`

## Phase 8: OWASP Security & Performance Hardening
- [x] `Rack::Attack` rate limiting, scanner blocking, and JSON:API 429 errors
- [x] `Bullet` N+1 query elimination and eager-loading verification
- [x] Comprehensive RSpec test suite passing across all modules

## Phase 9: Documentation & Runbook
- [x] Complete `README.md` with architecture runbook and execution commands
