/// <reference path="../pb_data/types.d.ts" />

// Geräte (Mühlen, Brüher, Filter …) mit Wartungsaufgaben. Fällig wird eine
// Aufgabe nach Tagen und/oder nach Anzahl der Brühungen mit dem Gerät.

const OPEN = { listRule: "", viewRule: "", createRule: "", updateRule: "", deleteRule: "" };
const DATES = [
  { name: "created", type: "autodate", onCreate: true, onUpdate: false },
  { name: "updated", type: "autodate", onCreate: true, onUpdate: true },
];

migrate(
  (app) => {
    const equipment = new Collection({
      type: "base",
      name: "equipment",
      ...OPEN,
      fields: [
        { name: "name", type: "text", required: true, max: 120 },
        {
          name: "type", type: "select", required: true, maxSelect: 1,
          values: ["grinder", "brewer", "machine", "kettle", "scale", "filter", "other"],
        },
        { name: "notes", type: "text", max: 2000 },
        ...DATES,
      ],
    });
    app.save(equipment);

    app.save(new Collection({
      type: "base",
      name: "maintenance",
      ...OPEN,
      fields: [
        { name: "equipment_id", type: "relation", required: true, collectionId: equipment.id, maxSelect: 1, cascadeDelete: true },
        { name: "title", type: "text", required: true, max: 120 },
        { name: "interval_days", type: "number", min: 0, onlyInt: true },
        { name: "interval_brews", type: "number", min: 0, onlyInt: true },
        { name: "last_done_at", type: "date" },
        ...DATES,
      ],
      indexes: ["CREATE INDEX idx_maintenance_equipment ON maintenance (equipment_id)"],
    }));

    const brews = app.findCollectionByNameOrId("brews");
    brews.fields.add(new RelationField({ name: "equipment_ids", collectionId: equipment.id, maxSelect: 20, cascadeDelete: false }));
    app.save(brews);
  },
  (app) => {
    const brews = app.findCollectionByNameOrId("brews");
    brews.fields.removeByName("equipment_ids");
    app.save(brews);
    app.delete(app.findCollectionByNameOrId("maintenance"));
    app.delete(app.findCollectionByNameOrId("equipment"));
  },
);
