/// <reference path="../pb_data/types.d.ts" />

// Bestandsänderungen ohne Brühung: verschüttet, verschenkt, Mühle eingestellt …
// `amount_g` > 0 ist eine Entnahme, < 0 eine Korrektur nach oben.
migrate(
  (app) => {
    app.save(new Collection({
      type: "base",
      name: "stock_adjustments",
      listRule: "", viewRule: "", createRule: "", updateRule: "", deleteRule: "",
      fields: [
        {
          name: "bag_id", type: "relation", required: true, maxSelect: 1, cascadeDelete: true,
          collectionId: app.findCollectionByNameOrId("bags").id,
        },
        { name: "amount_g", type: "number", required: true },
        { name: "reason", type: "select", required: true, maxSelect: 1, values: ["spilled", "gifted", "dial_in", "correction", "other"] },
        { name: "note", type: "text", max: 500 },
        { name: "adjusted_at", type: "date" },
        { name: "created", type: "autodate", onCreate: true, onUpdate: false },
        { name: "updated", type: "autodate", onCreate: true, onUpdate: true },
      ],
      indexes: ["CREATE INDEX idx_stock_adjustments_bag ON stock_adjustments (bag_id)"],
    }));
  },
  (app) => app.delete(app.findCollectionByNameOrId("stock_adjustments")),
);
