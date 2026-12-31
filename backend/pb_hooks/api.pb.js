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
