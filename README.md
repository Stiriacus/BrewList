# BrewList

[Website](https://stiriacus.github.io/BrewList/) | **English** | [Deutsch](README.de.md)

[![CI](https://github.com/Stiriacus/BrewList/actions/workflows/ci.yml/badge.svg)](https://github.com/Stiriacus/BrewList/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/Stiriacus/BrewList)](https://github.com/Stiriacus/BrewList/releases)

Self-hosted web app for coffee lovers: bean inventory, guided brew assistant, brew log with flavor profiles, recipe calculator, roaster map and consumption statistics. Runs entirely in your own homelab, no cloud account needed.

- **Frontend:** Flutter Web (Material 3, Inter), Riverpod, go_router, fl_chart, flutter_map
- **Backend:** PocketBase (SQLite, REST + realtime, file uploads)
- **Delivery:** Nginx (SPA + reverse proxy for `/api` and `/_/`), Docker Compose

![Coffee list with detail panel](docs/images/en/coffees.png)

| Brew assistant | Brew log with flavor profile |
|---|---|
| ![Brew assistant](docs/images/en/timer.png) | ![Brew log with flavor profile](docs/images/en/brew-log.png) |

![Insights in dark mode](docs/images/en/insights.png)

![Roaster map](docs/images/en/roasters.png)

<p align="center">
  <img src="docs/images/en/phone-coffees.png" width="270" alt="Coffee list on a phone">
  &nbsp;&nbsp;
  <img src="docs/images/en/phone-insights.png" width="270" alt="Insights on a phone">
</p>

## Features

| Area | What it does |
|---|---|
| **Coffee list** | Catalog with search, filters (status, roast level, favorites) and a detail panel, plus a **shelf view** (open / in stock / empty) with fill-level bars, sortable. Each coffee can have several **bags** with their own roast date and price. Resting time and drinking window by roast level or per coffee, warning after 90 days; frozen bags do not age. Stock can also be changed without a brew. |
| **Add coffee** | *Import* tab (configurable external API, otherwise a bundled list of 50 coffees) and *Manual* tab. Photos are shrunk to 1200 px JPEG in the browser. |
| **Brew assistant** | Pick a method or recipe, adjust dose and ratio (water and steps scale live), circular timer with step timeline, target water weight, countdown and sounds before each step, optional Bluetooth scale, screen stays on. "Finish & log" prefills the log form. |
| **Brew log** | History with text search, period and filters, optional readings (TDS with extraction, water, pressure, preinfusion), details with a radar chart (acidity, sweetness, body, bitterness, aroma) compared with the average for that coffee, "brew again". **Stock is deducted automatically**, corrected when you edit or delete a brew, with a notice when a bag runs out. |
| **Calculator & recipes** | Ratio calculator (filter/espresso), bloom suggestion, recipe library with 6 presets (Hoffmann V60, Kasuya 4:6, AeroPress, espresso 1:2, Chemex, French press) and a step editor for your own. **Share** by link, QR code or file and **import** from Tandoor, Mealie, Nextcloud Cookbook and recipe pages. |
| **Roasters** | List and map (OpenStreetMap, sepia style) with distance from your location, profiles with coffees and average rating. 8 sample roasters included. |
| **Insights** | KPIs (grams, cups per day, spending, average price per cup, average rating), trend, shares by method and origin, flavor cloud, top coffees, sweet spot per coffee. Week, month, year or all time. |
| **Settings** | Shopping list (move items to stock), defaults shared by all devices, equipment with **maintenance reminders**, external sources, backup and restore with photos, CSV for Excel, system status, demo data. |
| **API & MCP** | Everything can be controlled by [REST API and MCP server](docs/API.md), e.g. from Claude or your own scripts. Optional password and API key. |

**Languages:** English and German. The browser language decides by default (German for German browsers, otherwise English); change it in *Settings*. Numbers, dates, currency format and CSV export follow the language. Your own data is not translated. The bundled content (preset recipes, sample roasters, import list, demo data) is currently **German only**.

**Appearance:** light, dark or *system* (default, follows your device), also in *Settings*.

Responsive: navigation rail from 700 px, bottom navigation below that. Installable as a PWA.

## Quick start

You need Docker with the Compose plugin. BrewList is then available at `http://<host>:8080` (change the port with `BREWLIST_PORT` in `.env`).

### Prebuilt images

Images for `linux/amd64` and `linux/arm64` (e.g. Raspberry Pi) are in the GitHub Container Registry. All you need is one file from the [latest release](https://github.com/Stiriacus/BrewList/releases/latest):

```bash
mkdir -p brewlist && cd brewlist && curl -fLO https://github.com/Stiriacus/BrewList/releases/latest/download/docker-compose.yml
```

```bash
docker compose up -d
```

To update:

```bash
docker compose pull && docker compose up -d
```

### From source

```bash
git clone https://github.com/Stiriacus/BrewList.git && cd BrewList && cp .env.example .env
```

```bash
docker compose up -d --build
```

The first build downloads Flutter and takes a few minutes.

### Without Docker

Every [release](https://github.com/Stiriacus/BrewList/releases/latest) has ready-made packages for Linux (`x64`, `arm64`, `armv7`), Windows and macOS with PocketBase included. Unpack and start, for example on Linux:

```bash
curl -fL https://github.com/Stiriacus/BrewList/releases/latest/download/brewlist-linux-x64.tar.gz | tar xz && cd brewlist-*/ && ./start.sh
```

On Windows run `start.bat`. Port, password and API key go into a file named `.env` in the same folder (template: `env.example`). Your data is in `pb_data`: to update, back up that folder and move it to the new version together with `.env`. The packages are not signed, so Windows and macOS warn on first start (see `README.txt` in the package).

### `.env`

| Variable | Meaning | Default |
|---|---|---|
| `BREWLIST_VERSION` | Prebuilt images only: version, e.g. `1.0.0` | `latest` |
| `BREWLIST_PORT` | Host port of the Nginx container | `8080` |
| `TZ` | Container time zone | `Europe/Berlin` |
| `PB_ADMIN_EMAIL` / `PB_ADMIN_PASSWORD` | Creates or updates a PocketBase superuser on start (dashboard at `/_/`) | empty |
| `BREWLIST_PASSWORD` | Password for the app, at least 8 characters. Empty = open to everyone on the network | empty |
| `BREWLIST_API_KEY` | Key for scripts and MCP (`Authorization: Bearer …`), at least 20 characters | empty |

Data lives in the `pb_data` volume. Database migrations (`backend/pb_migrations`) run automatically on start and create the collections, preset recipes and sample roasters.

### Access protection

Set `BREWLIST_PASSWORD` in `.env` and restart: the app then asks for the password once per device (sessions last 90 days). Changing the password logs out all devices, removing it opens the app again. `BREWLIST_API_KEY` gives scripts and MCP clients access without the password. If either is set, data can no longer be read or changed without logging in. Photos stay reachable for anyone who knows their (random) URL. Outside your home network, always put HTTPS in front.

### Backup

- In the app: *Settings → Download backup*. The ZIP holds all data and photos and can be restored in the same place (merge or replace). JSON backups from version 1.0 are supported too.
- Everything: back up the volume, for example

```bash
docker run --rm -v brewlist_pb_data:/data -v "$PWD":/backup alpine tar czf /backup/pb_data.tgz -C /data .
```

(The volume name depends on the Compose project name: `docker volume ls`.)

## Security

BrewList is a **single-user app**. Without a password and API key it is open: anyone who can reach the page can read and change the data.

- Set a password ([Access protection](#access-protection)), run it only in your LAN/VPN **or** put a reverse proxy with authentication in front (Authelia, Authentik, basic auth, …). `docker-compose.yml` has a commented-out Traefik example.
- The PocketBase dashboard `/_/` is protected by the superuser; block it in the proxy as well if needed.

## Notes

- **Bluetooth scale** (experimental): Web Bluetooth only works in Chromium browsers (Chrome, Edge, Android) and only over HTTPS or on `localhost`. Decent Scale, Felicita and scales with the standard *Weight Scale Service* are supported. Without a scale, the assistant runs on time alone.
- **Wake lock and location** also need HTTPS (except on `localhost`).
- **External coffee API:** enter a URL with the placeholder `{q}` in the settings, e.g. `https://example.org/api/coffees?search={q}`. It should return JSON (a list or `results`/`items`/`data`); common field names are mapped automatically. Without a URL, or on errors, the bundled list is used.
- **Offline / homelab:** CanvasKit and fonts are bundled, nothing is loaded from Google CDNs. Only the map tiles come from the internet (OpenStreetMap by default; you can set your own tile server).
- **Server URL:** the app talks to its own origin by default (`/api` through Nginx). You can change this in the settings.

## Development

You need Flutter ≥ 3.50 and PocketBase ≥ 0.40.

Start PocketBase locally:

```bash
cd backend && pocketbase serve --http=127.0.0.1:8090 --dir=./pb_data --migrationsDir=./pb_migrations --hooksDir=./pb_hooks
```

Run the frontend against it:

```bash
cd frontend && flutter run -d chrome --dart-define=PB_URL=http://127.0.0.1:8090
```

Tests and static analysis:

```bash
cd frontend && flutter test && flutter analyze
```

```bash
cd backend && PB_BIN=/path/to/pocketbase node --test tests/*.test.js
```

### Translations

Texts are ARB files per area: `frontend/lib/l10n/parts/<area>_de.arb` and `_en.arb` (German is the template). After changes, merge them and generate the code:

```bash
cd frontend && tool/l10n.sh
```

The script checks for duplicate keys, missing translations and mismatched placeholders. Widgets read texts through `context.l10n.<key>`, code without a `BuildContext` through the global `l10n`. A new language needs one `<area>_<language>.arb` per area, an entry in `supportedAppLocales` (`lib/l10n/l10n.dart`) and an option in the settings.

### Colors and dark mode

All colors come from `KColors` (`frontend/lib/core/theme.dart`), which reads the active `KPalette`. Please don't hard-code colors in widgets: use a token or add one to both palettes. `test/theme_test.dart` checks the contrast of both. Illustrations exist as `name.svg` and `name_dark.svg`; `themedAsset()` picks the right one.

### CI

`.github/workflows/ci.yml` runs on pushes to `main` and `claude/**` and on every pull request: analysis, unit and API tests, then a Docker build with an HTTP smoke test of the whole stack, and a multi-arch build (amd64 + arm64).

### Publishing a release

Every file `release-notes/vX.Y.Z.md` describes one release: the commit (`current` = the pushed state) and title at the top, the notes below. Once it is on `main`, `publish-releases.yml` runs the CI, creates missing releases with their tags and uses `release.yml` to build multi-arch images (GHCR) and packages for all platforms. `latest` always points to the highest version, except pre-releases such as `v1.2.0-rc.1`. Failed builds can be repeated under *Actions → Release → Run workflow* with the tag.

Also raise the version in `frontend/pubspec.yaml`, `frontend/lib/core/constants.dart`, `backend/pb_hooks/lib/version.js` and both Dockerfiles first (default for your own builds).

New GHCR packages start out private. After the first release, set both packages to public once under *Package settings → Change visibility*, otherwise `docker compose pull` fails without a login.

## Project structure

```
backend/                 PocketBase image
  pb_migrations/         Schema and seeds
  pb_hooks/              Server logic: stock, login, backup, recipes, MCP
  tests/                 API tests (Node.js)
frontend/
  lib/core/              Theme, router, brew math, inventory logic, formatting
  lib/data/              Models, PocketBase client, repository, export, scale, browser APIs
  lib/features/          coffees, timer, brews, recipes, roasters, analytics, settings
  lib/shared/            Reusable widgets, form fields, navigation
  lib/l10n/              Translations (ARB files per area, generated code)
  assets/                Icons, logo, placeholders, font, import/recipe data
deploy/                  Compose file for prebuilt images, start scripts without Docker
site/                    Website (GitHub Pages)
release-notes/           One file per release
tool/                    Build and test packages
docs/API.md              REST API and MCP
docs/images/             Screenshots (en, de)
docker-compose.yml       Compose file for building from source
```

## Licenses

*Inter* font under the SIL Open Font License (`frontend/assets/fonts/OFL.txt`). Map data © OpenStreetMap contributors.
