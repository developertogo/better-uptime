# Implementation Status & Completed Plan

All 9 Phases of the **BetterUptime** platform port from OneUptime have been successfully designed, implemented, and verified!

---

## 🎯 Architecture Summary

1. **Framework & Engine:**
   - Ruby on Rails 8.0.x series running on bare-metal with zero Docker dependency.
   - Hotwire Turbo, Vue.js 3 islands, Importmaps, and Tailwind CSS.
   - Polished dark mode UI/UX theme (`#0B0F17` / `#0F172A`).

2. **Swappable High-Throughput Storage Tiers:**
   - **Database:** Single SQLite in WAL mode (`storage/better_uptime.sqlite3`).
   - **Cache Store Adapter (`Storage::CacheStore`):** `sqlite` (via `cache_entries` table) $\leftrightarrow$ `redis` (via `REDIS_URL`).
   - **TimeSeries Store Adapter (`Storage::TimeSeriesStore`):** `sqlite` (bulk `insert_all` on `telemetry_metrics`, `telemetry_logs`, `telemetry_traces`, `monitor_ping_results`) $\leftrightarrow$ `clickhouse` (via `CLICKHOUSE_URL`).

3. **Core Domain & Actor Pipeline:**
   - `UptimeMonitor`, `Incident`, `IncidentTimeline`, `StatusPage`, `StatusPageComponent`, `OnCallSchedule`.
   - `Monitors::CreateActor` & `Monitors::ExecuteProbeActor` for automated probe benchmarking and incident dispatch.
   - `ProbeRunnerJob` concurrent batch probe execution using `Concurrent::Promises`.

4. **REST API & Interactive Documentation:**
   - Strict JSON:API v1.1 standards using `jsonapi-serializer` and `pagy` pagination.
   - OpenAPI 3.0 Interactive Documentation with dark-mode Swagger UI at `/api/docs`.

5. **OWASP Security & Optimization:**
   - `Rack::Attack` rate limiting, bad bot blocking, path-traversal protection, and JSON:API 429 errors.
   - `Bullet` N+1 query detection and elimination.
   - Full 31-example RSpec test suite covering models, adapters, actors, jobs, and security requests.

---

## 🚀 Key Web UI Routes

| Route | View Description |
| :--- | :--- |
| `/` or `/monitors` | Monitors table with 90-day SLA strips and latency badges |
| `/monitors/new` | Create new HTTP/SSL/Ping/Port monitors |
| `/monitors/:id` | Detailed monitor health history and recent 24-hour probe checks |
| `/incidents` | Real-time Incident War Room and active severity filter |
| `/incidents/:id` | War Room incident timeline and status transitions |
| `/on-call` | 24/7 On-Call rotation schedule cards with timezone support |
| `/heartbeats` | Cron job dead-man switches with copyable `curl` tokens |
| `/status-pages` | Public branded customer status pages |
| `/reporting` | SLA analytics, MTTR, MTTA, and incident frequency histograms (1:1 from `uptime_reporting.png`) |
| `/api/docs` | Interactive Swagger API Documentation |
| `/api/v1/monitors` | JSON:API v1.1 Monitors REST endpoint |
