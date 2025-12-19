#!/usr/bin/env bash
set -euo pipefail

# Apply Supabase migrations/policies against a target project.
# Requires: supabase CLI authenticated (service role) and SUPABASE_DB_URL or project ref.

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
POLICY_DIR="$ROOT_DIR/supabase/policies"
MIGRATIONS_DIR="$ROOT_DIR/supabase/migrations"

if ! command -v supabase >/dev/null 2>&1; then
  echo "supabase CLI not found. Install from https://supabase.com/docs/guides/cli." >&2
  exit 1
fi

if [ -z "${SUPABASE_DB_URL:-}" ] && [ -z "${SUPABASE_PROJECT_ID:-}" ]; then
  echo "Set SUPABASE_DB_URL or SUPABASE_PROJECT_ID before running apply." >&2
  exit 1
fi

echo "Applying migrations in $MIGRATIONS_DIR..."
if [ -d "$MIGRATIONS_DIR" ]; then
  supabase db push --db-url "${SUPABASE_DB_URL:-}" --project-ref "${SUPABASE_PROJECT_ID:-}" --file "$MIGRATIONS_DIR"
else
  echo "No migrations directory found, skipping."
fi

echo "Applying policies in $POLICY_DIR..."
if [ -d "$POLICY_DIR" ]; then
  for policy in "$POLICY_DIR"/*.sql; do
    [ -e "$policy" ] || continue
    echo "Applying $policy"
    supabase db execute --file "$policy" --db-url "${SUPABASE_DB_URL:-}" --project-ref "${SUPABASE_PROJECT_ID:-}"
  done
else
  echo "No policies directory found, skipping."
fi

echo "Apply complete."
