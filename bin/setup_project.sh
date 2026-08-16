#!/usr/bin/env bash
set -e

echo "=========================================================="
echo "🚀 Setting up / Updating BetterUptime (Rails 8 + SQLite)"
echo "=========================================================="

cd "$(dirname "$0")/.."

# 1. Install gems via Bundler
echo "📦 Installing gems via Bundler..."
bundle install

# 2. Setup Database & Run Migrations
echo "🗄️ Preparing Database & Running Migrations..."
cp -n .env.example .env 2>/dev/null || true
bundle exec rails db:prepare

# 3. Build Tailwind CSS Assets
echo "🎨 Compiling Tailwind CSS..."
bundle exec rails tailwindcss:build

echo ""
echo "=========================================================="
echo "✅ BetterUptime Setup & Sync Complete!"
echo "To start the development server:"
echo "  bin/dev   (or bundle exec rails server)"
echo "=========================================================="
