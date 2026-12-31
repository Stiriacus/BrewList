#!/bin/sh
set -e

ARGS="--dir=/pb/pb_data --migrationsDir=/pb/pb_migrations --hooksDir=/pb/pb_hooks --hooksWatch=false"

# Optional: Superuser für das Admin-Dashboard (/_/) automatisch anlegen/aktualisieren.
if [ -n "$PB_ADMIN_EMAIL" ] && [ -n "$PB_ADMIN_PASSWORD" ]; then
  /pb/pocketbase superuser upsert "$PB_ADMIN_EMAIL" "$PB_ADMIN_PASSWORD" $ARGS >/dev/null
  echo "Superuser $PB_ADMIN_EMAIL bereit."
fi

exec /pb/pocketbase serve --http=0.0.0.0:8090 $ARGS "$@"
