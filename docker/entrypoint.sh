#!/usr/bin/env bash
set -e

DATA_DIR="${LARDER_DATA:-/app/data}"
mkdir -p "$DATA_DIR"

if [ -n "${IGA_POSTCODE:-}" ] && [ -f "$DATA_DIR/larder.db" ]; then
  python3 -c "
import os, sqlite3
db_path = os.path.join(os.environ.get('LARDER_DATA', '/app/data'), 'larder.db')
conn = sqlite3.connect(db_path)
conn.execute(
    \"UPDATE store_settings SET postcode = ? WHERE store = 'iga' AND (postcode IS NULL OR postcode = '')\",
    (os.environ['IGA_POSTCODE'].strip(),)
)
conn.commit()
" || true
fi

if [ "${LARDER_ENABLE_SCHEDULER:-true}" = "true" ]; then
  echo "Starting Larder built-in scheduler (supercronic)..."
  supercronic /app/docker/crontab >> "$DATA_DIR/scheduler.log" 2>&1 &
fi

exec uvicorn app.main:app --host "${LARDER_HOST:-0.0.0.0}" --port "${LARDER_PORT:-8000}"