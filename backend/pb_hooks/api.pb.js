/// <reference path="../pb_data/types.d.ts" />

// Eigene Endpunkte unter /api/brewlist/. Alles andere läuft über die normale
// PocketBase-API (/api/collections/<name>/records).

routerAdd("GET", "/api/brewlist/export", (e) => {
  require(`${__hooks}/lib/auth.js`).requireAccess(e);
  const backup = require(`${__hooks}/lib/backup.js`);
  return e.json(200, backup.exportAll(e.app));
});

// ?mode=merge (Standard) oder ?mode=replace
routerAdd("POST", "/api/brewlist/import", (e) => {
  require(`${__hooks}/lib/auth.js`).requireAccess(e);
  const backup = require(`${__hooks}/lib/backup.js`);
  const info = e.requestInfo();
  const mode = info.query["mode"] || "merge";
  if (mode !== "merge" && mode !== "replace") throw new BadRequestError("mode must be merge or replace.");
  return e.json(200, backup.importAll(e.app, info.body, mode === "replace"));
}, $apis.bodyLimit(64 * 1024 * 1024));

// ?format=brewlist (Standard) | schema | tandoor | html, ?lang=de | en
routerAdd("GET", "/api/brewlist/recipes/{id}/export", (e) => {
  require(`${__hooks}/lib/auth.js`).requireAccess(e);
  const query = e.request.url.query();
  const rec = e.app.findRecordById("recipes", e.request.pathValue("id"));
  const out = require(`${__hooks}/lib/recipes.js`).exportAs(rec, query.get("format"), query.get("lang"));
  return typeof out === "string" ? e.html(200, out) : e.json(200, out);
});

// Body: Rezept(e) als JSON oder { "text": "<JSON oder HTML>" }. ?dry_run=1 legt nichts an.
routerAdd("POST", "/api/brewlist/recipes/import", (e) => {
  require(`${__hooks}/lib/auth.js`).requireAccess(e);
  const { importAll } = require(`${__hooks}/lib/recipes.js`);
  const body = JSON.parse(JSON.stringify(e.requestInfo().body));
  const input = typeof body.text === "string" && !body["@type"] ? body.text : body;
  const dry = ["1", "true"].includes(e.request.url.query().get("dry_run"));
  return e.json(200, { results: importAll(e.app, input, dry) });
}, $apis.bodyLimit(8 * 1024 * 1024));

// Vorrat mit Frische, letzte Brühungen, Einkaufsliste und fällige Wartung.
routerAdd("GET", "/api/brewlist/overview", (e) => {
  require(`${__hooks}/lib/auth.js`).requireAccess(e);
  return e.json(200, require(`${__hooks}/lib/domain.js`).overview(e.app));
});

// ?from=2026-01-01&to=2026-02-01 (beide optional, `to` ausschließlich)
routerAdd("GET", "/api/brewlist/statistics", (e) => {
  require(`${__hooks}/lib/auth.js`).requireAccess(e);
  const query = e.request.url.query();
  return e.json(200, require(`${__hooks}/lib/domain.js`).statistics(e.app, query.get("from"), query.get("to")));
});
