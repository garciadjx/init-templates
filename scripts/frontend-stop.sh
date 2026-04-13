#!/usr/bin/env bash
set -euo pipefail

APP_DIR="/opt/myapp"
RUN_DIR="$APP_DIR/run"
PID_FILE="$RUN_DIR/frontend.pid"

if [ ! -f "$PID_FILE" ]; then
  echo "Frontend is not running (no PID file)"
  exit 0
fi

PID="$(cat "$PID_FILE" 2>/dev/null || true)"

if [ -z "${PID:-}" ]; then
  echo "Invalid frontend PID file"
  rm -f "$PID_FILE"
  exit 0
fi

if kill -0 "$PID" 2>/dev/null; then
  kill "$PID" 2>/dev/null || true

  for _ in $(seq 1 10); do
    if kill -0 "$PID" 2>/dev/null; then
      sleep 1
    else
      break
    fi
  done

  if kill -0 "$PID" 2>/dev/null; then
    kill -9 "$PID" 2>/dev/null || true
  fi
fi

rm -f "$PID_FILE"
echo "Frontend stopped"