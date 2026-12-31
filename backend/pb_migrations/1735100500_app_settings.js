/// <reference path="../pb_data/types.d.ts" />

// Gemeinsame Einstellungen aller Geräte: genau ein Eintrag mit fester ID
// (siehe pb_hooks/settings.pb.js). Sprache, Darstellung und Server-Adresse
// bleiben auf dem jeweiligen Gerät.
migrate(
  (app) => app.save(new Collection({
    type: "base",
    name: "app_settings",
    listRule: "", viewRule: "", createRule: "", updateRule: "", deleteRule: "",
    fields: [
      { name: "default_grinder", type: "text", max: 120 },
      { name: "default_method", type: "text", max: 40 },
      { name: "default_dose_g", type: "number", min: 0 },
      { name: "default_temp_c", type: "number", min: 0, max: 100 },
      { name: "default_ratio", type: "number", min: 0 },
      { name: "external_api_url", type: "text", max: 1000 },
      { name: "tile_url", type: "text", max: 1000 },
      { name: "created", type: "autodate", onCreate: true, onUpdate: false },
      { name: "updated", type: "autodate", onCreate: true, onUpdate: true },
    ],
  })),
  (app) => app.delete(app.findCollectionByNameOrId("app_settings")),
);
