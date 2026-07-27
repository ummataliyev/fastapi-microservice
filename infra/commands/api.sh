#!/bin/sh
set -e

WORKERS=${GUNICORN_WORKERS:-4}
BIND=${GUNICORN_BIND:-0.0.0.0:8000}
TIMEOUT=${GUNICORN_TIMEOUT:-120}
# Recycle workers so RSS cannot ratchet forever. A long-lived worker keeps its
# all-time peak allocation instead of returning it to the OS, so any service that
# passes sizeable payloads through a request handler climbs until something dies.
# A service built from this template hit exactly that: 4 workers grew to
# 825/489/460/336MB (2.1GB) over 13 days, ~120MB/day, and a restart dropped it
# straight back to ~430MB — a high-water mark, not a leak.
MAX_REQUESTS=${GUNICORN_MAX_REQUESTS:-1000}
MAX_REQUESTS_JITTER=${GUNICORN_MAX_REQUESTS_JITTER:-100}

exec uv run gunicorn src.main:app \
  --workers "${WORKERS}" \
  --worker-class uvicorn.workers.UvicornWorker \
  --bind "${BIND}" \
  --timeout "${TIMEOUT}" \
  --max-requests "${MAX_REQUESTS}" \
  --max-requests-jitter "${MAX_REQUESTS_JITTER}" \
  --access-logfile - \
  --error-logfile -
