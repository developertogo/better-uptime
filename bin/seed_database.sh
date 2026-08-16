#!/usr/bin/env bash
set -e

echo "=========================================================="
echo "🚀 Populating BetterUptime Database with Realistic Seed Data"
echo "=========================================================="

cd "$(dirname "$0")/.."

# 1. Run migrations to ensure all tables exist
echo "📦 Ensuring database schema is up-to-date..."
bundle exec rails db:migrate

# 2. Run seed script
echo "🌱 Running db/seeds.rb..."
bundle exec rails db:seed

echo ""
echo "✨ Seeding complete! You can now start the server with bin/dev"
