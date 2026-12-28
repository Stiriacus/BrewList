# BrewList Frontend – Multi-Stage: Flutter-Web-Build → Nginx.

# ---------- Stage 1: Build ----------
# Läuft immer auf der Architektur des Build-Rechners: Das Ergebnis ist reines
# HTML/JS/WASM und für amd64 und arm64 identisch – so muss Flutter bei
# Multi-Arch-Builds nicht emuliert werden.
FROM --platform=$BUILDPLATFORM debian:bookworm-slim AS build

ARG FLUTTER_VERSION=3.50.4
ARG APP_VERSION=1.0.0

RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates curl git xz-utils unzip \
 && rm -rf /var/lib/apt/lists/*

RUN curl -fsSL "https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_${FLUTTER_VERSION}-stable.tar.xz" \
    | tar -xJ -C /opt \
 && git config --global --add safe.directory /opt/flutter

ENV PATH="/opt/flutter/bin:${PATH}"
RUN flutter --disable-analytics >/dev/null 2>&1 || true \
 && flutter config --enable-web --no-cli-animations >/dev/null \
 && flutter precache --web

WORKDIR /app
COPY pubspec.yaml pubspec.lock ./
RUN flutter pub get

COPY . .
RUN flutter build web --release --no-wasm-dry-run --no-web-resources-cdn --web-content-hash --dart-define=APP_VERSION=${APP_VERSION}

# ---------- Stage 2: Serve ----------
FROM nginx:1.27-alpine

COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/build/web /usr/share/nginx/html

EXPOSE 80
HEALTHCHECK --interval=30s --timeout=5s --retries=3 CMD wget -q --spider http://127.0.0.1/healthz || exit 1
