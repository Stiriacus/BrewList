#!/usr/bin/env bash
# Baut die Pakete für den Betrieb ohne Docker: je Plattform eines mit PocketBase
# und eines ohne (brewlist-web.tar.gz). Die Dateinamen sind in jeder Version
# gleich, damit Links auf „releases/latest/download/…“ gültig bleiben.
#
#   tool/package.sh <version> <fertige Web-App> <Zielordner> [Quellcode]
#
# „Quellcode“ ist der Stand der Version (Standard: dieses Repository). So lassen
# sich auch ältere Versionen paketieren. PLATFORMS schränkt die Auswahl ein.
set -euo pipefail

version=$1 web=$(realpath "$2")
mkdir -p "$3"
out=$(realpath "$3")
root=$(realpath "$(dirname "$0")/..")
src=$(realpath "${4:-$root}")
read -ra platforms <<<"${PLATFORMS:-linux_amd64 linux_arm64 linux_armv7 darwin_amd64 darwin_arm64 windows_amd64 windows_arm64}"

test -f "$web/index.html" || { echo "Keine Web-App in $web" >&2; exit 1; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

app="$tmp/app/brewlist-$version"
mkdir -p "$app"
cp -r "$web" "$app/pb_public"
cp -r "$src/backend/pb_migrations" "$app/pb_migrations"
if [ -d "$src/backend/pb_hooks" ]; then # erst ab 1.1.0
  cp -r "$src/backend/pb_hooks" "$app/pb_hooks"
  echo "module.exports = \"$version\";" > "$app/pb_hooks/lib/version.js"
fi
cp "$src/.env.example" "$app/env.example"
chmod -R u=rwX,go=rX "$tmp/app"
tar czf "$out/brewlist-web.tar.gz" --owner=0 --group=0 -C "$tmp/app" "brewlist-$version"

pb=$(sed -n 's/^ARG PB_VERSION=//p' "$src/backend/Dockerfile")
base="https://github.com/pocketbase/pocketbase/releases/download/v$pb"
curl -fsSL --retry 3 "$base/checksums.txt" -o "$tmp/checksums.txt"
cp "$root/deploy/standalone/README.txt" "$app/"

for p in "${platforms[@]}"; do
  zip="pocketbase_${pb}_$p.zip"
  curl -fsSL --retry 3 "$base/$zip" -o "$tmp/$zip"
  (cd "$tmp" && grep "  $zip\$" checksums.txt | sha256sum -c --quiet -)
  rm -f "$app"/pocketbase* "$app"/start.*
  unzip -qo "$tmp/$zip" -d "$tmp/pb"
  mv "$tmp/pb/LICENSE.md" "$app/LICENSE-PocketBase.md"
  mv "$tmp/pb"/pocketbase* "$app/"
  rm -rf "$tmp/pb" "${tmp:?}/$zip"
  name="brewlist-${p/darwin/macos}"
  name=${name//_/-}
  name=${name/amd64/x64}
  if [[ $p == windows* ]]; then
    sed 's/$/\r/' "$root/deploy/standalone/start.bat" > "$app/start.bat"
    rm -f "$out/$name.zip"
    (cd "$tmp/app" && zip -qr "$out/$name.zip" "brewlist-$version")
  else
    cp "$root/deploy/standalone/start.sh" "$app/start.sh"
    chmod 755 "$app/start.sh" "$app/pocketbase"
    tar czf "$out/$name.tar.gz" --owner=0 --group=0 -C "$tmp/app" "brewlist-$version"
  fi
  echo "$name"
done
