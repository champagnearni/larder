#!/usr/bin/env bash
set -e

mkdir -p "${LARDER_DATA:-/app/data}"

if [ "${LARDER_ENABLE_SCHEDULER:-true}" = "true" ]; then
  echo "Starting Larder built-in scheduler (supercronic)..."
  supercronic /app/docker/crontab >> "${LARDER_DATA:-/app/data}/scheduler.log" 2>&1 &
fi

exec uvicorn app.main:app --host "${LARDER_HOST:-0.0.0.0}" --port "${LARDER_PORT:-8000}"
