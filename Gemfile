source "https://rubygems.org"

ruby ">= 3.3.0"

# Core Rails 8
gem "rails", "~> 8.0.0"
gem "bootsnap", require: false
gem "propshaft"
gem "sqlite3", ">= 2.1"
gem "puma", ">= 6.0"
gem "importmap-rails"
gem "turbo-rails"
gem "stimulus-rails"
gem "tailwindcss-rails"

# Solid Stack (Zero-Docker Queue, Cable & Cache)
gem "solid_queue"
gem "solid_cable"
gem "solid_cache"

# Performance & Pagination
gem "pagy", "~> 43.6"

# Service & Actor Architecture
gem "service_actor", "~> 3.8"

# API, Serialization & OpenAPI
gem "jsonapi-serializer"
gem "rswag-api"
gem "rswag-ui"

# Security & OWASP Hardening
gem "bcrypt", "~> 3.1.7"
gem "rotp", "~> 6.3"
gem "rqrcode", "~> 2.2"
gem "rack-attack", "~> 6.7"

# Swappable Production Drivers (Redis & ClickHouse)
gem "redis", "~> 5.3", require: false
gem "clickhouse-ruby", require: false
gem "faraday", "~> 2.10"
gem "concurrent-ruby", "~> 1.3"

# Utilities
gem "jbuilder"
gem "dotenv-rails", groups: [:development, :test]

group :development, :test do
  gem "debug", platforms: %i[ mri windows ]
  gem "rspec-rails", "~> 7.1"
  gem "factory_bot_rails"
  gem "shoulda-matchers"
  gem "webmock"
  gem "timecop"
  gem "bullet"
  gem "brakeman", require: false
  gem "rubocop-rails-omakase", require: false
  gem "rswag-specs"
end

group :development do
  gem "web-console"
end
