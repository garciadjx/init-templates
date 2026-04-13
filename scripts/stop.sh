#!/usr/bin/env bash
set -euo pipefail

APP_DIR="/opt/myapp"

stop_pid_file() {
  local pid_file="$1"
  if [ -f "$pid_file" ]; then
    PID="$(cat "$pid_file")"
    if [ -n "${PID:-}" ] && kill -0 "$PID" 2>/dev/null; then
      kill "$PID" 2>/dev/null || true
      sleep 2
      kill -9 "$PID" 2>/dev/null || true
    fi
    rm -f "$pid_file"
  fi
}

stop_pid_file "$APP_DIR/backend.pid"
stop_pid_file "$APP_DIR/frontend.pid"