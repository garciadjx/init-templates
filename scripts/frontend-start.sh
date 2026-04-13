#!/usr/bin/env bash
set -euo pipefail

APP_NAME="myapp"
APP_DIR="/opt/myapp"
FRONTEND_DIR="$APP_DIR/frontend"
RUN_DIR="$APP_DIR/run"
LOG_DIR="$APP_DIR/logs"
PID_FILE="$RUN_DIR/frontend.pid"

mkdir -p "$RUN_DIR" "$LOG_DIR"

if [ -f "$APP_DIR/.env" ]; then
  set -a
  . "$APP_DIR/.env"
  set +a
fi

cd "$FRONTEND_DIR"

if [ -f "$PID_FILE" ]; then
  OLD_PID="$(cat "$PID_FILE" 2>/dev/null || true)"
  if [ -n "${OLD_PID:-}" ] && kill -0 "$OLD_PID" 2>/dev/null; then
    echo "Frontend already running with PID $OLD_PID"
    exit 0
  else
    rm -f "$PID_FILE"
  fi
fi

# Sustituye este comando por el real.
# Ejemplos:
#   npm start
#   npm run serve
#   node server.js
FRONTEND_CMD="${FRONTEND_CMD:-npm start}"

nohup bash -c "$FRONTEND_CMD" >> "$LOG_DIR/frontend.log" 2>&1 &
PID=$!

echo "$PID" > "$PID_FILE"
echo "Frontend started with PID $PID"