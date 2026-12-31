#!/usr/bin/env bash
# Entpackt ein Linux-Paket, startet es und prüft App, API und Version.
#   tool/test-package.sh <brewlist-linux-x64.tar.gz> <version>
set -euo pipefail

tmp=$(mktemp -d)
pid=
trap '[ -z "$pid" ] || kill "$pid"; rm -rf "$tmp"' EXIT
tar xzf "$1" -C "$tmp"
cd "$tmp/brewlist-$2"

printf 'BREWLIST_PORT=18080\r\n# Kommentar\nBREWLIST_API_KEY="ein$(x) Schlüssel & mehr"\n' > .env
./start.sh > start.log 2>&1 &
pid=$!
base=http://127.0.0.1:18080
curl -fsS --retry 30 --retry-delay 1 --retry-connrefused -o /dev/null "$base/api/health" || { cat start.log; exit 1; }

curl -fsS "$base/coffees" | grep -q flutter_bootstrap.js
auth='Authorization: Bearer ein$(x) Schlüssel & mehr'
test "$(curl -fsS -H "$auth" "$base/api/collections/recipes/records" | jq .totalItems)" -ge 6
if [ -d pb_hooks ]; then
  curl -fsS "$base/api/brewlist/info" | jq -e .login_required > /dev/null
  curl -fsS -H "$auth" -X POST "$base/api/mcp" -d '{"jsonrpc":"2.0","id":1,"method":"initialize"}' |
    jq -e --arg v "$2" '.result.serverInfo.version == $v' > /dev/null
fi
echo "Paket $2 startet und antwortet."
