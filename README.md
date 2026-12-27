# BrewList

Selbst gehostete Web-App für Kaffeeliebhaber: Bohnen-Inventar, geführter Brüh-Assistent, Brüh-Log mit Geschmacksprofil, Rezeptrechner, Röstereien-Karte und Konsum-Statistiken. Läuft komplett im eigenen Homelab, ohne Cloud-Konto.

- **Frontend:** Flutter Web (Material 3, Inter), Riverpod, go_router, fl_chart, flutter_map
- **Backend:** PocketBase (SQLite, REST + Realtime, Datei-Uploads)
- **Auslieferung:** Nginx (SPA + Reverse Proxy für `/api` und `/_/`), Docker Compose

## Funktionen

| Bereich | Inhalt |
|---|---|
| **Kaffeeliste** | Katalog mit Suche und Filtern (Status, Röstgrad, Favoriten) und Detail-Panel; alternative **Regal-Ansicht** (Aktiv / Vorrat / Leer) mit Füllstandsbalken. Warnung bei Röstdatum > 90 Tage. |
| **Kaffee hinzufügen** | Tab *Import* (externe API konfigurierbar, sonst mitgelieferte Liste mit 50 Sorten) und Tab *Manuell*. Fotos werden im Browser auf 1200 px JPEG verkleinert. |
| **Brüh-Assistent** | Methode/Rezept wählen, Dosis und Ratio anpassen (Wasser und Phasen skalieren live), Kreis-Timer mit Phasen-Zeitleiste, Soll-Wassermenge, optionale Bluetooth-Waage, Bildschirm bleibt an. „Abschließen & Loggen“ füllt das Log-Formular vor. |
| **Brüh-Log** | Chronik mit Filtern, Detail mit Netzdiagramm (Säure, Süße, Körper, Bitterkeit, Aroma) im Vergleich zum Sorten-Durchschnitt, „Erneut brühen“. **Automatischer Bestandsabzug** inkl. Korrektur beim Bearbeiten/Löschen und Hinweis bei leerer Packung. |
| **Rechner & Rezepte** | Ratio-Rechner (Filter/Espresso), Bloom-Empfehlung, Rezept-Bibliothek mit 6 Presets (Hoffmann V60, Kasuya 4:6, AeroPress, Espresso 1:2, Chemex, French Press) und eigenem Phasen-Editor. |
| **Röstereien** | Liste, Karte (OpenStreetMap, Sepia-Stil) mit Entfernung zum eigenen Standort, Profil mit Sorten und Ø Bewertung. 8 Beispiel-Röstereien vorinstalliert. |
| **Einblicke** | KPIs (Gramm, Tassen/Tag, Ausgaben, Ø Preis/Tasse, Ø Bewertung), Verlauf, Methoden- und Herkunftsanteile, Aromen-Wolke, Top-Sorten, Sweet-Spot je Sorte. Zeitraum Woche/Monat/Jahr/Gesamt. |
| **Einstellungen** | Einkaufsliste (→ „in den Vorrat“), Standard-Equipment, externe Quellen, Export (JSON-Backup, CSV für Excel), System-Status, Demo-Daten. |

**Sprachen:** Deutsch und Englisch. Standard ist die Browsersprache (Deutsch für deutschsprachige Browser, sonst Englisch), umschaltbar unter *Einstellungen → Sprache*. Zahlen, Datum, Währung und CSV-Export folgen der Sprache (Deutsch: Dezimalkomma und `;`, Englisch: Dezimalpunkt und `,`). Eigene Daten wie Sortennamen, Rezepte und Notizen werden nicht übersetzt.

Responsiv: ab 700 px Navigation-Rail links, darunter Bottom-Navigation (5 Ziele + „Mehr“). Installierbar als PWA.

## Schnellstart

Voraussetzung: Docker mit Compose-Plugin.

```bash
cp .env.example .env
```

```bash
docker compose up -d --build
```

Danach erreichbar unter `http://<host>:8080` (Port über `BREWLIST_PORT` in `.env`). Der erste Build lädt Flutter herunter und dauert einige Minuten.

### `.env`

| Variable | Bedeutung | Standard |
|---|---|---|
| `BREWLIST_PORT` | Port des Nginx-Containers auf dem Host | `8080` |
| `TZ` | Zeitzone der Container | `Europe/Berlin` |
| `PB_ADMIN_EMAIL` / `PB_ADMIN_PASSWORD` | Legt beim Start einen PocketBase-Superuser an bzw. aktualisiert ihn (Dashboard unter `/_/`) | leer |

Die Daten liegen im Volume `pb_data`. Datenbank-Migrationen (`backend/pb_migrations`) laufen beim Start automatisch und legen Collections, Preset-Rezepte und Beispiel-Röstereien an.

### Backup

- In der App: *Einstellungen → Export → JSON-Backup*.
- Komplett: Volume sichern, z. B.

```bash
docker run --rm -v brewlist_pb_data:/data -v "$PWD":/backup alpine tar czf /backup/pb_data.tgz -C /data .
```

(Der Volume-Name hängt vom Compose-Projektnamen ab: `docker volume ls`.)

## Sicherheit

BrewList ist eine **Einzelnutzer-App ohne Login**. Die PocketBase-API-Regeln sind offen, d. h. jeder, der die Seite erreicht, kann Daten lesen und ändern.

- Nur im LAN/VPN betreiben **oder** einen Reverse Proxy mit Authentifizierung vorschalten (Authelia, Authentik, Basic Auth …). Ein Traefik-Beispiel steht auskommentiert in `docker-compose.yml`.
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
cd backend && pocketbase serve --http=127.0.0.1:8090 --migrationsDir=./pb_migrations
```

Frontend gegen den lokalen Server:

```bash
cd frontend && flutter run -d chrome --dart-define=PB_URL=http://127.0.0.1:8090
```

Tests und statische Analyse:

```bash
cd frontend && flutter test && flutter analyze
```

Die Unit-Tests decken Sprachauswahl und Formate je Sprache, Ratio/Bloom-Berechnung, Phasen-Skalierung, Timer-Fortschritt, Bestandsabzug, Röstfrische-Warnung, Statistiken, CSV-Export, API-Mapping und Waagen-Protokolle ab.

### Übersetzungen

Die Texte liegen als ARB-Bausteine je Bereich in `frontend/lib/l10n/parts/<bereich>_de.arb` und `_en.arb` (Deutsch ist die Vorlage). Nach Änderungen zusammenführen und den Code erzeugen:

```bash
cd frontend && tool/l10n.sh
```

Das Skript prüft doppelte Schlüssel, fehlende Übersetzungen und abweichende Platzhalter. In Widgets werden Texte über `context.l10n.<schlüssel>` gelesen, in Code ohne `BuildContext` über das globale `l10n`. Eine weitere Sprache braucht je Baustein eine Datei `<bereich>_<sprache>.arb`, einen Eintrag in `supportedAppLocales` (`lib/l10n/l10n.dart`) und die Auswahl in den Einstellungen.

Produktions-Build wie im Dockerfile:

```bash
cd frontend && flutter build web --release --no-web-resources-cdn --web-content-hash
```

## Projektstruktur

```
backend/                 PocketBase-Image, Migrationen (Schema + Seeds)
frontend/
  lib/core/              Theme, Router, Brüh-Mathematik, Inventar-Logik, Formatierung
  lib/data/              Modelle, PocketBase-Client, Repository, Export, Waage, Browser-APIs
  lib/features/          coffees, timer, brews, recipes, roasters, analytics, settings
  lib/shared/            Wiederverwendbare Widgets, Formularfelder, Navigation
  lib/l10n/              Übersetzungen (ARB-Bausteine je Bereich, erzeugter Code)
  tool/l10n.sh           Übersetzungen zusammenführen und prüfen
  assets/                Icons, Logo, Platzhalter, Schrift, Import-/Rezeptdaten
  nginx.conf             SPA-Auslieferung und API-Proxy
docker-compose.yml
```

## Lizenzen

Schrift *Inter* unter SIL Open Font License (`frontend/assets/fonts/OFL.txt`). Kartendaten © OpenStreetMap-Mitwirkende.
