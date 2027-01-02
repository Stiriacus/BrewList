# BrewList

[Website](https://stiriacus.github.io/BrewList/de/) | [English](README.md) | **Deutsch**

[![CI](https://github.com/Stiriacus/BrewList/actions/workflows/ci.yml/badge.svg)](https://github.com/Stiriacus/BrewList/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/Stiriacus/BrewList)](https://github.com/Stiriacus/BrewList/releases)

Selbst gehostete Web-App für Kaffeeliebhaber: Bohnen-Inventar, geführter Brüh-Assistent, Brüh-Log mit Geschmacksprofil, Rezeptrechner, Röstereien-Karte und Konsum-Statistiken. Läuft komplett im eigenen Homelab, ohne Cloud-Konto.

- **Frontend:** Flutter Web (Material 3, Inter), Riverpod, go_router, fl_chart, flutter_map
- **Backend:** PocketBase (SQLite, REST + Realtime, Datei-Uploads)
- **Auslieferung:** Nginx (SPA + Reverse Proxy für `/api` und `/_/`), Docker Compose

![Kaffeeliste mit Detail-Panel](docs/images/de/coffees.png)

| Brüh-Assistent | Brüh-Log mit Geschmacksprofil |
|---|---|
| ![Brüh-Assistent](docs/images/de/timer.png) | ![Brüh-Log mit Geschmacksprofil](docs/images/de/brew-log.png) |

![Einblicke im dunklen Modus](docs/images/de/insights.png)

![Röstereien-Karte](docs/images/de/roasters.png)

<p align="center">
  <img src="docs/images/de/phone-coffees.png" width="270" alt="Kaffeeliste auf dem Handy">
  &nbsp;&nbsp;
  <img src="docs/images/de/phone-insights.png" width="270" alt="Einblicke auf dem Handy">
</p>

## Funktionen

| Bereich | Inhalt |
|---|---|
| **Kaffeeliste** | Katalog mit Suche und Filtern (Status, Röstgrad, Favoriten) und Detail-Panel; alternative **Regal-Ansicht** (Aktiv / Vorrat / Leer) mit Füllstandsbalken, sortierbar. Eine Sorte kann mehrere **Packungen** mit eigenem Röstdatum und Preis haben. Ruhezeit und Trinkfenster je Röstgrad oder Sorte, Warnung ab 90 Tagen; eingefrorene Packungen altern nicht. Der Bestand lässt sich auch ohne Brühung ändern. |
| **Kaffee hinzufügen** | Tab *Import* (externe API konfigurierbar, sonst mitgelieferte Liste mit 50 Sorten) und Tab *Manuell*. Fotos werden im Browser auf 1200 px JPEG verkleinert. |
| **Brüh-Assistent** | Methode/Rezept wählen, Dosis und Ratio anpassen (Wasser und Phasen skalieren live), Kreis-Timer mit Phasen-Zeitleiste, Soll-Wassermenge, Countdown und Töne vor jeder Phase, optionale Bluetooth-Waage, Bildschirm bleibt an. „Abschließen & Loggen“ füllt das Log-Formular vor. |
| **Brüh-Log** | Chronik mit Textsuche, Zeitraum und Filtern, optionale Messwerte (TDS mit Extraktion, Wasser, Druck, Preinfusion), Detail mit Netzdiagramm (Säure, Süße, Körper, Bitterkeit, Aroma) im Vergleich zum Sorten-Durchschnitt, „Erneut brühen“. **Automatischer Bestandsabzug** inkl. Korrektur beim Bearbeiten/Löschen und Hinweis bei leerer Packung. |
| **Rechner & Rezepte** | Ratio-Rechner (Filter/Espresso), Bloom-Empfehlung, Rezept-Bibliothek mit 6 Presets (Hoffmann V60, Kasuya 4:6, AeroPress, Espresso 1:2, Chemex, French Press) und eigenem Phasen-Editor. **Teilen** per Link, QR-Code oder Datei, **Import** aus Tandoor, Mealie, Nextcloud Cookbook und Rezeptseiten. |
| **Röstereien** | Liste, Karte (OpenStreetMap, Sepia-Stil) mit Entfernung zum eigenen Standort, Profil mit Sorten und Ø Bewertung. 8 Beispiel-Röstereien vorinstalliert. |
| **Einblicke** | KPIs (Gramm, Tassen/Tag, Ausgaben, Ø Preis/Tasse, Ø Bewertung), Verlauf, Methoden- und Herkunftsanteile, Aromen-Wolke, Top-Sorten, Sweet-Spot je Sorte. Zeitraum Woche/Monat/Jahr/Gesamt. |
| **Einstellungen** | Einkaufsliste (→ „in den Vorrat“), Standardwerte für alle Geräte, Equipment mit **Wartungserinnerung**, externe Quellen, Backup samt Fotos sichern und einspielen, CSV für Excel, System-Status, Demo-Daten. |
| **API & MCP** | Alles ist per [REST-API und MCP-Server](docs/API.de.md) steuerbar, z. B. aus Claude oder eigenen Skripten. Passwort und API-Schlüssel optional. |

**Sprachen:** Deutsch und Englisch. Standard ist die Browsersprache (Deutsch für deutschsprachige Browser, sonst Englisch), umschaltbar unter *Einstellungen → Sprache*. Zahlen, Datum, Währung und CSV-Export folgen der Sprache (Deutsch: Dezimalkomma und `;`, Englisch: Dezimalpunkt und `,`). Eigene Daten wie Sortennamen, Rezepte und Notizen werden nicht übersetzt.

**Darstellung:** Hell, Dunkel oder *System* (Standard: folgt dem Gerät und wechselt mit, wenn das Gerät umschaltet). Umschaltbar unter *Einstellungen → Sprache / Language → Darstellung*. Der dunkle Modus nutzt warme Espresso-Töne mit etwas hellerem Kupfer. Karte, Platzhalterbilder, Diagramme, Ladebildschirm und Browserleiste passen sich an.

Responsiv: ab 700 px Navigation-Rail links, darunter Bottom-Navigation (5 Ziele + „Mehr“). Installierbar als PWA.

## Schnellstart

Voraussetzung: Docker mit Compose-Plugin. Danach ist BrewList unter `http://<host>:8080` erreichbar (Port über `BREWLIST_PORT` in `.env`).

### Mit fertigen Images

Images für `linux/amd64` und `linux/arm64` (z. B. Raspberry Pi) liegen in der GitHub Container Registry. Es reicht eine Datei aus dem [aktuellen Release](https://github.com/Stiriacus/BrewList/releases/latest):

```bash
mkdir -p brewlist && cd brewlist && curl -fLO https://github.com/Stiriacus/BrewList/releases/latest/download/docker-compose.yml
```

```bash
docker compose up -d
```

Aktualisieren:

```bash
docker compose pull && docker compose up -d
```

### Aus dem Quellcode

```bash
git clone https://github.com/Stiriacus/BrewList.git && cd BrewList && cp .env.example .env
```

```bash
docker compose up -d --build
```

Der erste Build lädt Flutter herunter und dauert einige Minuten.

### Ohne Docker

Jedes [Release](https://github.com/Stiriacus/BrewList/releases/latest) enthält fertige Pakete für Linux (`x64`, `arm64`, `armv7`), Windows und macOS, PocketBase ist dabei. Entpacken und starten, z. B. unter Linux:

```bash
curl -fL https://github.com/Stiriacus/BrewList/releases/latest/download/brewlist-linux-x64.tar.gz | tar xz && cd brewlist-*/ && ./start.sh
```

Unter Windows `start.bat` starten. Port, Passwort und API-Schlüssel stehen in einer Datei `.env` im selben Ordner (Vorlage: `env.example`). Die Daten liegen in `pb_data`: Zum Aktualisieren den Ordner sichern und zusammen mit `.env` in die neue Version verschieben. Die Pakete sind nicht signiert, Windows und macOS warnen deshalb beim ersten Start (siehe `README.txt` im Paket).

### `.env`

| Variable | Bedeutung | Standard |
|---|---|---|
| `BREWLIST_VERSION` | Nur mit fertigen Images: Version, z. B. `1.0.0` | `latest` |
| `BREWLIST_PORT` | Port des Nginx-Containers auf dem Host | `8080` |
| `TZ` | Zeitzone der Container | `Europe/Berlin` |
| `PB_ADMIN_EMAIL` / `PB_ADMIN_PASSWORD` | Legt beim Start einen PocketBase-Superuser an bzw. aktualisiert ihn (Dashboard unter `/_/`) | leer |
| `BREWLIST_PASSWORD` | Passwort für die App, mindestens 8 Zeichen. Leer = offen für alle im Netz | leer |
| `BREWLIST_API_KEY` | Schlüssel für Skripte und MCP (`Authorization: Bearer …`), mindestens 20 Zeichen | leer |

Die Daten liegen im Volume `pb_data`. Datenbank-Migrationen (`backend/pb_migrations`) laufen beim Start automatisch und legen Collections, Preset-Rezepte und Beispiel-Röstereien an.

### Zugriffsschutz

`BREWLIST_PASSWORD` in der `.env` setzen und neu starten: Die App fragt dann je Gerät einmal nach dem Passwort (Sitzungen gelten 90 Tage). Ein neues Passwort meldet alle Geräte ab, ohne Passwort ist die App wieder offen. `BREWLIST_API_KEY` gibt Skripten und MCP-Clients Zugriff ohne Passwort. Ist eines von beiden gesetzt, lassen sich Daten ohne Anmeldung weder lesen noch ändern. Fotos bleiben für alle erreichbar, die ihre (zufällige) Adresse kennen. Außerhalb des Heimnetzes immer HTTPS davorschalten.

### Backup

- In der App: *Einstellungen → Backup herunterladen*. Das ZIP enthält alle Daten und Fotos und lässt sich dort wieder einspielen (zusammenführen oder ersetzen). JSON-Backups aus Version 1.0 werden ebenfalls gelesen.
- Komplett: Volume sichern, z. B.

```bash
docker run --rm -v brewlist_pb_data:/data -v "$PWD":/backup alpine tar czf /backup/pb_data.tgz -C /data .
```

(Der Volume-Name hängt vom Compose-Projektnamen ab: `docker volume ls`.)

## Sicherheit

BrewList ist eine **Einzelnutzer-App**. Ohne Passwort und API-Schlüssel ist sie offen: Jeder, der die Seite erreicht, kann Daten lesen und ändern.

- Passwort setzen ([Zugriffsschutz](#zugriffsschutz)), nur im LAN/VPN betreiben **oder** einen Reverse Proxy mit Authentifizierung vorschalten (Authelia, Authentik, Basic Auth …). Ein Traefik-Beispiel steht auskommentiert in `docker-compose.yml`.
- Das PocketBase-Dashboard `/_/` ist durch den Superuser geschützt; bei Bedarf im Proxy zusätzlich sperren.

## Hinweise

- **Bluetooth-Waage** (experimentell): Web Bluetooth funktioniert nur in Chromium-Browsern (Chrome, Edge, Android) und nur über HTTPS oder `localhost`. Unterstützt werden Decent Scale, Felicita und Waagen mit dem Standard *Weight Scale Service*. Ohne Waage läuft der Assistent rein nach Zeit.
- **Wake Lock und Standort** brauchen ebenfalls HTTPS (außer `localhost`).
- **Externe Kaffee-API:** In den Einstellungen eine URL mit Platzhalter `{q}` hinterlegen, z. B. `https://example.org/api/coffees?search={q}`. Erwartet wird JSON (Liste oder `results`/`items`/`data`); gängige Feldnamen werden automatisch zugeordnet. Ohne URL oder bei Fehler wird die mitgelieferte Liste genutzt.
- **Offline / Homelab:** CanvasKit und Schrift werden mit ausgeliefert, die App lädt nichts von Google-CDNs. Nur die Kartenkacheln kommen aus dem Internet (Standard OpenStreetMap; eigener Tile-Server in den Einstellungen möglich).
- **Server-URL:** Standardmäßig spricht die App mit dem eigenen Origin (`/api` über Nginx). Für Sonderfälle in den Einstellungen änderbar.

## Entwicklung

Voraussetzungen: Flutter ≥ 3.50, PocketBase ≥ 0.40.

PocketBase lokal starten:

```bash
cd backend && pocketbase serve --http=127.0.0.1:8090 --dir=./pb_data --migrationsDir=./pb_migrations --hooksDir=./pb_hooks
```

Frontend gegen den lokalen Server:

```bash
cd frontend && flutter run -d chrome --dart-define=PB_URL=http://127.0.0.1:8090
```

Tests und statische Analyse:

```bash
cd frontend && flutter test && flutter analyze
```

```bash
cd backend && PB_BIN=/pfad/zu/pocketbase node --test tests/*.test.js
```

Die Unit-Tests decken Sprachauswahl und Formate je Sprache, Paletten-Auswahl und Kontraste (WCAG) beider Farbschemata, Ratio/Bloom-Berechnung, Phasen-Skalierung, Timer-Fortschritt, Bestandsabzug, Röstfrische-Warnung, Statistiken, CSV-Export, API-Mapping und Waagen-Protokolle ab.

### Übersetzungen

Die Texte liegen als ARB-Bausteine je Bereich in `frontend/lib/l10n/parts/<bereich>_de.arb` und `_en.arb` (Deutsch ist die Vorlage). Nach Änderungen zusammenführen und den Code erzeugen:

```bash
cd frontend && tool/l10n.sh
```

Das Skript prüft doppelte Schlüssel, fehlende Übersetzungen und abweichende Platzhalter. In Widgets werden Texte über `context.l10n.<schlüssel>` gelesen, in Code ohne `BuildContext` über das globale `l10n`. Eine weitere Sprache braucht je Baustein eine Datei `<bereich>_<sprache>.arb`, einen Eintrag in `supportedAppLocales` (`lib/l10n/l10n.dart`) und die Auswahl in den Einstellungen.

### Farben und dunkler Modus

Alle Farben kommen aus `KColors` (`frontend/lib/core/theme.dart`). Diese Werte lesen die aktive `KPalette` (`KPalette.light` / `KPalette.dark`), die `AppTheme.build` beim Aufbau der App setzt. Bitte keine festen Farbwerte in Widgets eintragen, sondern ein Token nehmen oder ein neues in beiden Paletten ergänzen. Der Test `test/theme_test.dart` prüft die Kontraste beider Paletten. Illustrationen gibt es als `name.svg` und `name_dark.svg`, `themedAsset()` wählt die passende.

### CI (GitHub Actions)

`.github/workflows/ci.yml` läuft bei jedem Push und Pull Request:

1. **Analyse & Tests:** `flutter analyze`, `flutter test` und die API-Tests gegen PocketBase. Außerdem wird geprüft, ob die erzeugten Übersetzungen zum Stand der ARB-Bausteine passen.
2. **Docker-Build & Smoke-Test:** `docker compose build` und `up --wait` bis beide Healthchecks grün sind. Danach HTTP-Prüfungen: Healthchecks, SPA-Deep-Link, lokal ausgeliefertes CanvasKit, PocketBase-Dashboard, Migrationen (Preset-Rezepte, Röstereien), Schreiben/Lesen/Löschen über die API und Realtime (SSE) durch Nginx. Bei Fehlern werden die Container-Logs ausgegeben.
3. **Multi-Arch-Build:** beide Images für `linux/amd64` und `linux/arm64` (z. B. Raspberry Pi). Der Flutter-Build läuft dabei nativ auf dem Runner (`--platform=$BUILDPLATFORM`), weil das Ergebnis architekturunabhängig ist.

### Release veröffentlichen

Jede Datei `release-notes/vX.Y.Z.md` beschreibt ein Release: oben der Commit (`current` = der gepushte Stand) und der Titel, darunter die Notizen. Sobald sie auf `main` liegt, prüft `publish-releases.yml` den Stand mit der CI, legt fehlende Releases samt Tag an und baut mit `release.yml` dafür Multi-Arch-Images (GHCR) und Pakete für alle Plattformen. `latest` zeigt immer auf die höchste Version, Vorabversionen wie `v1.2.0-rc.1` ausgenommen. Fehlgeschlagene Builds lassen sich unter *Actions → Release → Run workflow* mit dem Tag wiederholen.

Die Version vorher auch in `frontend/pubspec.yaml`, `frontend/lib/core/constants.dart`, `backend/pb_hooks/lib/version.js` und beiden Dockerfiles anheben (Standardwert für eigene Builds).

Neue GHCR-Pakete sind zunächst privat. Nach dem ersten Release beide Pakete einmalig unter *Package settings → Change visibility* auf öffentlich stellen, sonst schlägt `docker compose pull` ohne Anmeldung fehl.

### Produktions-Build

Wie im Dockerfile:

```bash
cd frontend && flutter build web --release --no-web-resources-cdn --web-content-hash
```

## Projektstruktur

```
backend/                 PocketBase-Image
  pb_migrations/         Schema und Startdaten
  pb_hooks/              Server-Logik: Bestand, Login, Backup, Rezepte, MCP
  tests/                 API-Tests (Node.js)
frontend/
  lib/core/              Theme, Router, Brüh-Mathematik, Inventar-Logik, Formatierung
  lib/data/              Modelle, PocketBase-Client, Repository, Export, Waage, Browser-APIs
  lib/features/          coffees, timer, brews, recipes, roasters, analytics, settings
  lib/shared/            Wiederverwendbare Widgets, Formularfelder, Navigation
  lib/l10n/              Übersetzungen (ARB-Bausteine je Bereich, erzeugter Code)
  tool/l10n.sh           Übersetzungen zusammenführen und prüfen
  assets/                Icons, Logo, Platzhalter, Schrift, Import-/Rezeptdaten
  nginx.conf             SPA-Auslieferung und API-Proxy
deploy/                  Compose-Datei für fertige Images, Startskripte ohne Docker
site/                    Projektseite (GitHub Pages)
release-notes/           Eine Datei je Release
tool/                    Pakete bauen und prüfen
docs/API.de.md           REST-API und MCP
docs/images/             Screenshots (en, de)
docker-compose.yml       Compose-Datei zum Selbstbauen
```

## Lizenzen

Schrift *Inter* unter SIL Open Font License (`frontend/assets/fonts/OFL.txt`). Kartendaten © OpenStreetMap-Mitwirkende.
