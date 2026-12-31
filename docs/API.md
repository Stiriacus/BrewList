# API and MCP

**English** | [Deutsch](API.de.md)

Everything the app stores can be read and changed through the API and by AI assistants through MCP. All three use the same server logic: a brew deducts its dose from the bag no matter where it was logged, and open apps update live.

## Access key

Create a key, enter it as `BREWLIST_API_KEY` in `.env` and restart:

```bash
openssl rand -hex 24
```

Send it with every request as `Authorization: Bearer <key>`. The key gives full access, including deleting. As soon as it is set, requests without it (or without a login) are rejected. If you use the app in the browser, set `BREWLIST_PASSWORD` as well, otherwise nobody can log in there. If neither is set, API and MCP are open to everyone on the network, just like the app.

## MCP

The address is `http://<host>:8080/api/mcp` (Streamable HTTP). For Claude Code:

```bash
claude mcp add --transport http brewlist http://<host>:8080/api/mcp --header "Authorization: Bearer <key>"
```

Programs that only start local MCP servers can use the bridge [`mcp-remote`](https://www.npmjs.com/package/mcp-remote) (needs Node.js):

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

`--allow-http` is only needed without HTTPS. Services in the cloud can only reach BrewList if it is available on the internet; use HTTPS and a key in that case.

| Tool | Purpose |
|---|---|
| `get_overview` | Stock with freshness, recent brews, shopping list, maintenance, settings |
| `get_statistics` | Brews, consumption, ratings and purchases in a period |
| `log_brew` | Log a brew; missing values come from the recipe or the settings |
| `add_coffee`, `add_bag` | New coffee (optionally with a bag), another bag |
| `adjust_stock`, `set_bag_state` | Change stock without a brew; open, freeze, thaw, finish a bag |
| `complete_maintenance` | Mark a maintenance task as done |
| `update_settings` | Change the shared settings |
| `export_recipe`, `import_recipes` | Exchange recipes |
| `describe_collections`, `list_records`, `get_record`, `create_record`, `update_record`, `delete_record` | Everything else, for every collection |

Example questions: “Which coffee should I drink next?”, “Log a V60 with 15 g of the Yirgacheffe, 4 stars”, “Import this recipe: …”.

Not available through MCP: uploading photos and restoring backups (both work through the REST API). The running brew timer lives in the browser and cannot be controlled from outside.

## REST

Every collection has the [PocketBase record API](https://pocketbase.io/docs/api-records/) under `/api/collections/<name>/records`:

| Collection | Contents |
|---|---|
| `coffees` | Coffees (varieties) |
| `bags` | Bags: stock, roast date, price, frozen |
| `brews` | Brew log |
| `stock_adjustments` | Stock changes without a brew |
| `recipes` | Recipes with phases |
| `roasters` | Roasters |
| `equipment`, `maintenance` | Equipment and its maintenance tasks |
| `shopping_list` | Shopping list |
| `app_settings` | Shared settings, one record with id `brewlistsetting` |

List the open bags:

```bash
curl -G -H "Authorization: Bearer $KEY" "http://<host>:8080/api/collections/bags/records" --data-urlencode "filter=status='active'" -d expand=coffee_id
```

Log a brew (the bag is chosen automatically, stock, ratio and extraction are calculated):

```bash
curl -X POST -H "Authorization: Bearer $KEY" -H "Content-Type: application/json" "http://<host>:8080/api/collections/brews/records" -d '{"coffee_id":"<id>","method":"v60","dose_g":15,"water_g":250,"brewed_at":"2026-01-01 08:00:00Z"}'
```

Upload a photo:

```bash
curl -X PATCH -H "Authorization: Bearer $KEY" -F image=@photo.jpg "http://<host>:8080/api/collections/coffees/records/<id>"
```

In addition there are these endpoints:

| Endpoint | Purpose |
|---|---|
| `GET /api/brewlist/info` | App name and whether a login is needed (no key required) |
| `GET /api/brewlist/overview` | Stock with freshness, recent brews, shopping list, maintenance |
| `GET /api/brewlist/statistics?from=2026-01-01&to=2026-02-01` | Statistics; both dates optional, `to` is exclusive |
| `GET /api/brewlist/recipes/{id}/export?format=schema&lang=en` | `brewlist`, `schema`, `tandoor` or `html` |
| `POST /api/brewlist/recipes/import?dry_run=1` | Recipe JSON, or `{"text": "<JSON or HTML>"}`; `dry_run` only previews |
| `GET /api/brewlist/export` | All data as JSON (without photos) |
| `POST /api/brewlist/import?mode=merge` | Restore; `merge` or `replace`. `replace` deletes everything that is not in the backup |
| `POST /api/mcp` | MCP server |

## Exchanging recipes

Formats for *Share* and *Import recipes* in the app, for REST and for MCP:

- **schema.org** (JSON-LD or HTML pages containing it): the common format of recipe apps and sites such as Mealie, Nextcloud Cookbook and Tandoor.
- **Tandoor:** ZIP exports in both directions. BrewList also reads the JSON of the Tandoor API.
- **BrewList:** link, QR code or file without any loss.

Recipe apps have no pour steps, so each phase becomes a step such as “Bloom (0:00–0:45, +50 g → 50 g): Wet evenly”. BrewList reads this back exactly. In other recipes it looks for dose, water, temperature and times in the text; what it had to guess is shown before saving.
