# BetterUptime

BetterUptime is a high-throughput, bare-metal native Rails 8 observability and uptime monitoring platform designed with a polished UI/UX, swappable SQLite/Redis/ClickHouse storage tiers, and a zero-Docker footprint.

---

## ⚡ First-Time Installation & Setup

For a new installation on a fresh machine or clone:

```bash
chmod +x bin/setup_project.sh
./bin/setup_project.sh
```

---

## 🚀 Quick Reference Commands

- **Start Web Application:** `bin/dev` (or `bundle exec rails server`)
- **Run Background Probes:** `bundle exec rails runner "ProbeRunnerJob.perform_now"`
- **Run Test Suite:** `bundle exec rspec --format documentation`
- **Interactive Swagger Docs:** **http://localhost:3000/api/docs**
- **Dashboard:** **http://localhost:3000**

---

## 🏗️ Core Subsystems & Completed Functionality

### 1. Uptime Monitoring Subsystem
- **Multi-type probes:** HTTP/HTTPS, SSL certificate validation, Ping/ICMP, Port, DNS.
- **Probe executor (`Monitors::ExecuteProbeActor`):** Latency benchmarking and automatic state evaluation.
- **Concurrent batch runner (`ProbeRunnerJob`):** High-throughput concurrent probe dispatching using `Concurrent::Promises`.
- **Visual indicators:** 90-day SLA visual strips, response time indicators, and real-time status badges.

### 2. Incident Management & War Room
- **Automatic incident generation:** Instantly opens an incident upon probe degradation or outage.
- **War room state machine:** *Investigating $\rightarrow$ Identified $\rightarrow$ Monitoring $\rightarrow$ Resolved*.
- **Timeline & Auto-recovery:** Timestamped incident activity timeline and automatic incident resolution when services recover.

### 3. On-Call & Escalations
- **Rotations:** Multi-tier on-call rotation schedules, shift handovers, and timezone handling.
- **Escalation policies:** Automated multi-level escalation thresholds.

### 4. Heartbeats & Cron Monitoring
- **Dead man's switch:** Background job and backup monitoring with copyable webhook tokens and grace-period alerts.

### 5. Status Pages
- **Public status pages:** Customer-facing branded status pages with service component groups, real-time status pills, and incident history.

### 6. Reporting & SLA Analytics
- **KPI Metrics:** MTTR (Mean Time to Resolution), MTTA (Mean Time to Acknowledge), incident counts, and outage frequency histograms.

### 7. Multi-Tenant User & API Layer
- **Multi-tenancy:** Teams and Organizations with role-based access (`owner`, `admin`, `member`, `viewer`).
- **Security:** Users with password digests (`has_secure_password`), TOTP 2FA (`rotp`), and ApiKeys with Bearer authentication.
- **REST API:** Strict JSON:API v1.1 endpoints (`/api/v1/*`) powered by `jsonapi-serializer` and `pagy` pagination.
- **Documentation:** Interactive OpenAPI 3.0 Swagger UI documentation at `/api/docs`.

### 8. Swappable Storage Tier
- **Cache Store:** `Storage::CacheStore` facade supporting **SQLite** (via `cache_entries` table) $\leftrightarrow$ **Redis** (via `REDIS_URL`).
- **TimeSeries Store:** `Storage::TimeSeriesStore` facade supporting **SQLite** (with bulk `insert_all` pipelines) $\leftrightarrow$ **ClickHouse** (via `CLICKHOUSE_URL`).

### 9. Security & Performance Hardening
- **`Rack::Attack`**: IP-based rate limiting, brute-force mitigation, path traversal blocking, and standard JSON:API 429 responses.
- **`Bullet`**: Proactive N+1 database query elimination and eager-loading detection.
- **RSpec Suite**: Comprehensive 31-example test suite covering models, storage adapters, actors, jobs, and security endpoints.
