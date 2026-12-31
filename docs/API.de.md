# API und MCP

[English](API.md) | **Deutsch**

Alles, was die App speichert, lässt sich über die API und per MCP auch von KI-Assistenten lesen und ändern. Alle drei nutzen dieselbe Logik auf dem Server: Eine Brühung zieht ihre Dosis von der Packung ab, egal wo sie eingetragen wurde, und geöffnete Apps aktualisieren sich live.

## Zugriffsschlüssel

Schlüssel erzeugen, als `BREWLIST_API_KEY` in die `.env` eintragen und neu starten:

```bash
openssl rand -hex 24
```

Er gehört in jede Anfrage als `Authorization: Bearer <Schlüssel>`. Der Schlüssel erlaubt alles, auch Löschen. Sobald er gesetzt ist, werden Anfragen ohne ihn (oder ohne Anmeldung) abgelehnt. Wer die App im Browser nutzt, setzt auch `BREWLIST_PASSWORD`, sonst kann sich dort niemand anmelden. Ist keines von beiden gesetzt, sind API und MCP wie die App offen für alle im Netz.

## MCP

Die Adresse ist `http://<host>:8080/api/mcp` (Streamable HTTP). Für Claude Code:

```bash
claude mcp add --transport http brewlist http://<host>:8080/api/mcp --header "Authorization: Bearer <key>"
```

Programme, die nur lokale MCP-Server starten, nutzen die Brücke [`mcp-remote`](https://www.npmjs.com/package/mcp-remote) (braucht Node.js):

```json
{
  "mcpServers": {
    "brewlist": {
      "command": "npx",
      "args": ["-y", "mcp-remote", "http://<host>:8080/api/mcp", "--allow-http", "--header", "Authorization:${AUTH}"],
      "env": { "AUTH": "Bearer <key>" }
    }
  }
}
```

`--allow-http` ist nur ohne HTTPS nötig. Dienste in der Cloud erreichen BrewList nur, wenn sie im Internet verfügbar ist; dann bitte mit HTTPS und Schlüssel.

| Werkzeug | Zweck |
|---|---|
| `get_overview` | Vorrat mit Frische, letzte Brühungen, Einkaufsliste, Wartung, Einstellungen |
| `get_statistics` | Brühungen, Verbrauch, Bewertungen und Einkäufe in einem Zeitraum |
| `log_brew` | Brühung eintragen; fehlende Werte kommen aus Rezept oder Einstellungen |
| `add_coffee`, `add_bag` | Neue Sorte (auf Wunsch mit Packung), weitere Packung |
| `adjust_stock`, `set_bag_state` | Bestand ohne Brühung ändern; Packung öffnen, einfrieren, auftauen, leeren |
| `complete_maintenance` | Wartung als erledigt eintragen |
| `update_settings` | Gemeinsame Einstellungen ändern |
| `export_recipe`, `import_recipes` | Rezepte austauschen |
| `describe_collections`, `list_records`, `get_record`, `create_record`, `update_record`, `delete_record` | Alles Übrige, für jede Collection |

Beispiele: „Welchen Kaffee sollte ich als Nächstes trinken?“, „Trag eine V60 mit 15 g vom Yirgacheffe ein, 4 Sterne“, „Importiere dieses Rezept: …“.

Nicht per MCP möglich: Fotos hochladen und Backups einspielen (beides geht per REST-API). Der laufende Brüh-Timer steckt im Browser und lässt sich nicht von außen steuern.

## REST

Jede Collection hat die [Datensatz-API von PocketBase](https://pocketbase.io/docs/api-records/) unter `/api/collections/<name>/records`:

| Collection | Inhalt |
|---|---|
| `coffees` | Sorten |
| `bags` | Packungen: Bestand, Röstdatum, Preis, eingefroren |
| `brews` | Brüh-Log |
| `stock_adjustments` | Bestandsänderungen ohne Brühung |
| `recipes` | Rezepte mit Phasen |
| `roasters` | Röstereien |
| `equipment`, `maintenance` | Geräte und ihre Wartungsaufgaben |
| `shopping_list` | Einkaufsliste |
| `app_settings` | Gemeinsame Einstellungen, ein Eintrag mit der ID `brewlistsetting` |

Offene Packungen auflisten:

```bash
curl -G -H "Authorization: Bearer $KEY" "http://<host>:8080/api/collections/bags/records" --data-urlencode "filter=status='active'" -d expand=coffee_id
```

Brühung eintragen (die Packung wird automatisch gewählt, Bestand, Ratio und Extraktion werden berechnet):

```bash
curl -X POST -H "Authorization: Bearer $KEY" -H "Content-Type: application/json" "http://<host>:8080/api/collections/brews/records" -d '{"coffee_id":"<id>","method":"v60","dose_g":15,"water_g":250,"brewed_at":"2026-01-01 08:00:00Z"}'
```

Foto hochladen:

```bash
curl -X PATCH -H "Authorization: Bearer $KEY" -F image=@photo.jpg "http://<host>:8080/api/collections/coffees/records/<id>"
```

Dazu kommen diese Endpunkte:

| Endpunkt | Zweck |
|---|---|
| `GET /api/brewlist/info` | App-Name und ob eine Anmeldung nötig ist (ohne Schlüssel) |
| `GET /api/brewlist/overview` | Vorrat mit Frische, letzte Brühungen, Einkaufsliste, Wartung |
| `GET /api/brewlist/statistics?from=2026-01-01&to=2026-02-01` | Statistik; beide Daten optional, `to` ausschließlich |
| `GET /api/brewlist/recipes/{id}/export?format=schema&lang=en` | `brewlist`, `schema`, `tandoor` oder `html` |
| `POST /api/brewlist/recipes/import?dry_run=1` | Rezept-JSON oder `{"text": "<JSON oder HTML>"}`; `dry_run` zeigt nur die Vorschau |
| `GET /api/brewlist/export` | Alle Daten als JSON (ohne Fotos) |
| `POST /api/brewlist/import?mode=merge` | Einspielen; `merge` oder `replace`. `replace` löscht alles, was nicht im Backup steht |
| `POST /api/mcp` | MCP-Server |

## Rezepte austauschen

Formate für *Teilen* und *Rezepte importieren* in der App, für REST und für MCP:

- **schema.org** (JSON-LD oder HTML-Seiten damit): das gemeinsame Format von Rezept-Apps und -Seiten wie Mealie, Nextcloud Cookbook und Tandoor.
- **Tandoor:** ZIP-Exporte in beide Richtungen. BrewList liest auch das JSON der Tandoor-API.
- **BrewList:** Link, QR-Code oder Datei ohne Verluste.

Rezept-Apps kennen keine Aufgüsse, deshalb wird jede Phase zu einem Schritt wie „Blooming (0:00–0:45, +50 g → 50 g): Gleichmäßig benetzen“. BrewList liest das genau so wieder ein. Bei fremden Rezepten sucht es Dosis, Wasser, Temperatur und Zeiten im Text; was geraten ist, steht vor dem Speichern dabei.
