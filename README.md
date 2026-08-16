# BetterUptime

BetterUptime is a high-throughput, bare-metal native Rails 8 observability and uptime monitoring platform designed with a polished UI/UX, two-tier navigation, real-time war room incident response, swappable SQLite/Redis/ClickHouse storage tiers, and zero-Docker footprint.

---

## ⚡ First-Time Installation & Setup

For a new installation on a fresh machine or clone:

```bash
# 1. Automated one-click setup (dependencies, database creation, migrations, and seed data)
chmod +x bin/setup_project.sh
./bin/setup_project.sh
```

Alternatively, to seed existing database models manually:
```bash
chmod +x bin/seed_database.sh
./bin/seed_database.sh
```

---

## 🚀 Quick Reference Commands

- **Start Web Application:** `bin/dev` (or `bundle exec rails server`)
- **Run Background Probes:** `bundle exec rails runner "ProbeRunnerJob.perform_now"`
- **Run Complete Test Suite:** `bundle exec rspec --format documentation`
- **Run OWASP Security Verification:** `bundle exec rspec spec/requests/owasp_top_10_spec.rb`
- **Interactive Swagger Docs:** **http://localhost:3000/api/docs**
- **Dashboard:** **http://localhost:3000**

---

## 🏗️ Core Subsystems & Architecture

### 1. Two-Tier Navigation & Theme Engine
- **Primary Icon Bar (`52px` / `#06090E`):** Fast app switcher (Monitors, Reporting, Settings), Swagger API docs, and user profile.
- **Secondary Sidebar (`220px` / `#0B0F17`):** Smooth collapsible contextual navigation with state persistence (`localStorage`).
- **High-Contrast Light / Dark Mode:** Instant theme switcher with moon/sun icons, zero black-highlight artifacts, and tailored contrast ratios.

### 2. Uptime Monitoring Subsystem
- **Multi-type probes:** HTTP/HTTPS, SSL certificate validation, Ping/ICMP, Port, DNS.
- **Probe executor (`Monitors::ExecuteProbeActor`):** Latency benchmarking and automatic state evaluation.
- **Concurrent batch runner (`ProbeRunnerJob`):** High-throughput concurrent probe dispatching using `Concurrent::Promises`.
- **Visual indicators:** 90-day SLA visual strips, response time indicators, and interactive category filter tabs (`All`, `HTTP`, `Ping`, `SSL`, `Port`).

### 3. Incident Management & War Room
- **Automatic incident generation:** Instantly opens an incident upon probe degradation or outage.
- **War room state machine:** *Investigating $\rightarrow$ Identified $\rightarrow$ Monitoring $\rightarrow$ Resolved*.
- **Timeline & Auto-recovery:** Timestamped incident activity timeline and automatic incident resolution when services recover.

### 4. Global Command Palette (`⌘K` / `Ctrl+K`)
- **Real-time fuzzy search:** Debounced live lookup across monitors, incidents, and status pages.
- **Global keyboard shortcut:** Accessible anywhere in the application with instant keyboard navigation.

### 5. On-Call & Escalations
- **Rotations:** Multi-tier on-call rotation schedules, shift handovers, and timezone handling.
- **Escalation policies:** Automated multi-level escalation thresholds.

### 6. Heartbeats & Cron Monitoring
- **Dead man's switch:** Background job and backup monitoring with copyable webhook tokens and grace-period alerts.

### 7. Status Pages
- **Public status pages:** Customer-facing branded status pages (`status.acmewidgets.com`) with service component groups, real-time status pills, and incident history.

### 8. Reporting & SLA Analytics
- **Dynamic time ranges:** 24h, 7d, 30d, and 90d filters recalculating MTTR, MTTA, and incident statistics.
- **Interactive histogram:** Hourly, daily, weekly, and monthly bucket breakdown with hover inspection and click-to-select comparisons.

### 9. Comprehensive Settings Subsystem (10 Submenus)
- **Account:** Personal profile settings (`/settings/account`).
- **Security:** Password rotation & multi-factor TOTP 2FA (`/settings/security`).
- **Look & Feel:** Brand accent colors & default theme options (`/settings/look-n-feel`).
- **Alerts:** Email, SMS, & Slack webhook channels (`/settings/push-notifications`).
- **Organization:** Company profile & billing contact (`/settings/organization/edit`).
- **Teams:** Member invitations & role management (`/settings/teams`).
- **Usage:** Resource utilization meters & quotas (`/settings/usage`).
- **Billing:** Active subscription tiers & invoice management (`/settings/billing`).
- **Single Sign-On (SSO):** SAML 2.0 / OIDC enterprise identity integration (`/settings/sso`).
- **API Tokens:** Bearer token generation & revocation (`/settings/global-api-tokens`).

### 10. Data Model & Soft Deletion Architecture
- **`SoftDeletable` concern:** Default kept scope (`where(deleted_at: nil)`), `soft_delete!`, and `restore!` methods across all primary models.
- **Multi-Tenant REST API v1.1:** Strict JSON:API compliance with Bearer token authentication.

### 11. Security & OWASP Top 10 Compliance
- Verified defense against all OWASP Top 10 vulnerabilities (`spec/requests/owasp_top_10_spec.rb`).
- `Rack::Attack` rate limiting, SQL injection defense, malicious bot/scanner blocking, and input sanitization against stored XSS.

---

## 📜 Initial Release Summary

```
feat: initial release of BetterUptime observability & uptime monitoring platform

- 2-Tier Navigation Bar (52px Icon Strip + 220px Collapsible Subnav) with Light/Dark Switcher
- Multi-Type Probe Engine (HTTP, SSL, ICMP Ping, TCP Port) with 90-day SLA strips
- Real-Time Incident War Room & State Machine
- Global Command Palette Search (Cmd+K / Ctrl+K)
- Public Status Pages & 24/7 On-Call Rotation Schedules
- Interactive Reporting & Histogram SLA Visualizer
- Complete 10-Submenu Settings Suite (Account, Security, Branding, Alerts, Teams, Billing, SSO, API Tokens)
- Multi-Tenant JSON:API REST API with Bearer Token Auth
- Soft Deletion Pattern (SoftDeletable concern)
- Full RSpec & OWASP Top 10 Security Verification Test Suites
```
