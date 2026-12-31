/// <reference path="../pb_data/types.d.ts" />

// Weitere Messwerte je Brühung. Leere Zahlenfelder speichert PocketBase als 0.
const FIELDS = [
  ["tds_pct", { max: 30 }],
  ["beverage_g", {}],
  ["extraction_pct", {}], // berechnet der Server (pb_hooks/lib/brewing.js)
  ["water_hardness_dh", { max: 100 }],
  ["pressure_bar", { max: 20 }],
  ["preinfusion_sec", { onlyInt: true }],
];

migrate(
  (app) => {
    const brews = app.findCollectionByNameOrId("brews");
    for (const [name, options] of FIELDS) brews.fields.add(new NumberField({ name, min: 0, ...options }));
    brews.fields.add(new TextField({ name: "water_recipe", max: 200 }));
    app.save(brews);
  },
  (app) => {
    const brews = app.findCollectionByNameOrId("brews");
    for (const name of [...FIELDS.map((f) => f[0]), "water_recipe"]) brews.fields.removeByName(name);
    app.save(brews);
  },
);
