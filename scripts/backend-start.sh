#!/usr/bin/env bash
set -euo pipefail

APP_NAME="myapp"
APP_DIR="/opt/myapp"
BACKEND_DIR="$APP_DIR/backend"
VENV_DIR="$APP_DIR/venv"
RUN_DIR="$APP_DIR/run"
LOG_DIR="$APP_DIR/logs"
PID_FILE="$RUN_DIR/backend.pid"

mkdir -p "$RUN_DIR" "$LOG_DIR"

if [ -f "$APP_DIR/.env" ]; then
  set -a
  . "$APP_DIR/.env"
  set +a
fi

cd "$BACKEND_DIR"

if [ -d "$VENV_DIR" ]; then
  . "$VENV_DIR/bin/activate"
fi

if [ -f "$PID_FILE" ]; then
  OLD_PID="$(cat "$PID_FILE" 2>/dev/null || true)"
  if [ -n "${OLD_PID:-}" ] && kill -0 "$OLD_PID" 2>/dev/null; then
    echo "Backend already running with PID $OLD_PID"
    exit 0
  else
    rm -f "$PID_FILE"
  fi
fi

# Sustituye este comando por el real de tu backend.
# Ejemplos:
#   Uvicorn:  uvicorn main:app --host 0.0.0.0 --port 8000
#   Gunicorn: gunicorn -w 4 -b 0.0.0.0:8000 main:app
#   Script:   python app.py
BACKEND_CMD="${BACKEND_CMD:-python app.py}"

nohup bash -c "$BACKEND_CMD" >> "$LOG_DIR/backend.log" 2>&1 &
PID=$!

echo "$PID" > "$PID_FILE"
echo "Backend started with PID $PID"