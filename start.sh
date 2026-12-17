#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT_DIR"

RAILS_PORT="${RAILS_PORT:-3000}"
WEBPACK_PORT="${WEBPACK_PORT:-3035}"
DB_NAME="${DB_NAME:-project_development}"
DB_WAIT_SECONDS="${DB_WAIT_SECONDS:-30}"

RAILS_PID=""
WEBPACK_PID=""
STARTED_DELAYED_JOB=0

log() {
  printf '\n[%s] %s\n' "$(date '+%H:%M:%S')" "$1"
}

start_postgres() {
  # Try common service managers without assuming sudo exists.
  if command -v service >/dev/null 2>&1; then
    if command -v sudo >/dev/null 2>&1; then
      sudo service postgresql start >/dev/null 2>&1 || true
    else
      service postgresql start >/dev/null 2>&1 || true
    fi
    return
  fi

  # On macOS, Homebrew is the common way to manage PostgreSQL.
  if [[ "$(uname -s)" == "Darwin" ]] && command -v brew >/dev/null 2>&1; then
    brew services start postgresql >/dev/null 2>&1 || true
  fi
}

require_command() {
  local command_name="$1"

  if ! command -v "$command_name" >/dev/null 2>&1; then
    echo "Missing required command: $command_name" >&2
    exit 1
  fi
}

cleanup() {
  set +e

  if [[ "$STARTED_DELAYED_JOB" -eq 1 ]]; then
    log "Stopping delayed job worker"
    bundle exec bin/delayed_job stop >/dev/null 2>&1 || true
  fi

  if [[ -n "$WEBPACK_PID" ]] && kill -0 "$WEBPACK_PID" >/dev/null 2>&1; then
    log "Stopping Shakapacker dev server"
    kill "$WEBPACK_PID" >/dev/null 2>&1 || true
    wait "$WEBPACK_PID" 2>/dev/null || true
  fi

  if [[ -n "$RAILS_PID" ]] && kill -0 "$RAILS_PID" >/dev/null 2>&1; then
    log "Stopping Rails server"
    kill "$RAILS_PID" >/dev/null 2>&1 || true
    wait "$RAILS_PID" 2>/dev/null || true
  fi
}

trap cleanup EXIT INT TERM

require_command ruby
require_command bundle
require_command yarn

log "Starting PostgreSQL service"
start_postgres

if command -v pg_isready >/dev/null 2>&1; then
  log "Waiting for PostgreSQL"
  for _ in $(seq 1 "$DB_WAIT_SECONDS"); do
    if pg_isready -q -d "$DB_NAME"; then
      break
    fi
    sleep 1
  done

  if ! pg_isready -q -d "$DB_NAME"; then
    echo "PostgreSQL is not ready for database '$DB_NAME'." >&2
    echo "Start PostgreSQL locally, then re-run ./start.sh" >&2
    exit 1
  fi
fi

log "Installing Ruby gems if needed"
bundle check >/dev/null 2>&1 || bundle install

log "Installing JavaScript packages if needed"
if [[ ! -d node_modules ]]; then
  yarn install --frozen-lockfile || yarn install
else
  yarn install --check-files --frozen-lockfile || yarn install --check-files || yarn install
fi

log "Preparing database"
bin/rails db:prepare

log "Seeding database"
bin/rails db:seed

mkdir -p log tmp/pids

log "Starting delayed job worker"
bundle exec bin/delayed_job start
STARTED_DELAYED_JOB=1

log "Starting Shakapacker dev server on port $WEBPACK_PORT"
bin/shakapacker-dev-server &
WEBPACK_PID=$!

log "Starting Rails server on http://localhost:$RAILS_PORT"
bin/rails server -p "$RAILS_PORT" &
RAILS_PID=$!

log "Application is starting"
echo "Rails:      http://localhost:$RAILS_PORT"
echo "Webpack:    http://localhost:$WEBPACK_PORT"
echo "Press Ctrl+C to stop everything"

wait "$RAILS_PID"
