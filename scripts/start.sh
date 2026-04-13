#!/usr/bin/env bash
# Single start script for an application
set -euo pipefail

APP_NAME="myapp"
APP_DIR="/opt/myapp"
BACKEND_DIR="$APP_DIR/backend"
FRONTEND_DIR="$APP_DIR/frontend"
VENV_DIR="$APP_DIR/venv"
LOG_DIR="$APP_DIR/logs"

mkdir -p "$LOG_DIR"

# Load environment if .env exists
if [ -f "$APP_DIR/.env" ]; then
  set -a
  . "$APP_DIR/.env"
  set +a
fi

cd "$APP_DIR"

# Activate Python virtual environment
if [ -d "$VENV_DIR" ]; then
  . "$VENV_DIR/bin/activate"
fi

# Start Python backend
#   - Flask: flask run --host 0.0.0.0 --port 8000
#   - FastAPI/Uvicorn: uvicorn main:app --host 0.0.0.0 --port 8000
#   - Django: gunicorn myproject.wsgi:application --bind 0.0.0.0:8000
cd "$BACKEND_DIR"
nohup python app.py >> "$LOG_DIR/backend.log" 2>&1 &
BACKEND_PID=$!

# Start frontend Node / React
# For production it is better to serve React from nginx.
# In case you prefer a Node process for debugging or whatever:
cd "$FRONTEND_DIR"
nohup npm start >> "$LOG_DIR/frontend.log" 2>&1 &
FRONTEND_PID=$!

# Save PIDs
echo "$BACKEND_PID" > "$APP_DIR/backend.pid"
echo "$FRONTEND_PID" > "$APP_DIR/frontend.pid"

# Wait for both processes
wait "$BACKEND_PID" "$FRONTEND_PID"