#!/bin/bash
# Bausteine zusammenführen und Lokalisierungs-Code erzeugen.
# Mit Sperre, damit parallele Aufrufe sich nicht in die Quere kommen.
set -e
cd "$(dirname "$0")/.."
export PATH=/opt/flutter/bin:$PATH
exec 9>/tmp/brewlist-l10n.lock
flock 9
python3 tool/l10n_merge.py
flutter gen-l10n 2>&1 | grep -v "^$" | grep -vi "agent-proxy\|google-analytics\|If a host\|README" || true
