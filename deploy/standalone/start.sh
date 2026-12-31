#!/bin/sh
# BrewList starten (Linux, macOS). Einstellungen stehen optional in „.env“,
# Vorlage: env.example.
set -e
cd "$(dirname "$0")"

# Zeilen lesen statt ausführen: Sonderzeichen in Passwörtern bleiben erhalten.
if [ -f .env ]; then
  cr=$(printf '\r')
  while IFS= read -r line || [ -n "$line" ]; do
    line=${line%"$cr"}
    key=${line%%=*}
    case "$line" in *=*) ;; *) continue ;; esac
    case "$key" in "" | [0-9]* | *[!A-Za-z0-9_]*) continue ;; esac
    value=${line#*=}
    case "$value" in \"*\") value=${value#\"}; value=${value%\"} ;; \'*\') value=${value#\'}; value=${value%\'} ;; esac
    export "$key=$value"
  done < .env
fi

set -- --dir=./pb_data --migrationsDir=./pb_migrations --hooksDir=./pb_hooks --hooksWatch=false "$@"
if [ -n "$PB_ADMIN_EMAIL" ] && [ -n "$PB_ADMIN_PASSWORD" ]; then
  ./pocketbase superuser upsert "$PB_ADMIN_EMAIL" "$PB_ADMIN_PASSWORD" "$@" >/dev/null
fi
echo "BrewList: http://localhost:${BREWLIST_PORT:-8080}"
exec ./pocketbase serve --http="0.0.0.0:${BREWLIST_PORT:-8080}" --publicDir=./pb_public "$@"
