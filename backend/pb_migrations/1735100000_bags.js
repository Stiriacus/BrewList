/// <reference path="../pb_data/types.d.ts" />

// Trennt Sorte (`coffees`: Stammdaten) und Packung (`bags`: Kauf, Röstdatum,
// Preis, Bestand). Ein Nachkauf ist damit eine weitere Packung derselben Sorte;
// Brühungen, Bewertungen und Sweet-Spot bleiben zusammen.
//
// Bisherige Nachkäufe wurden als exakte Kopie der Sorte angelegt. Solche Kopien
// (alle Stammdaten identisch) werden hier zur ältesten Sorte zusammengeführt.

const OPEN = { listRule: "", viewRule: "", createRule: "", updateRule: "", deleteRule: "" };

migrate(
  (app) => {
    const coffees = app.findCollectionByNameOrId("coffees");

    const bags = new Collection({
      type: "base",
      name: "bags",
      ...OPEN,
      fields: [
        {
          name: "coffee_id",
          type: "relation",
          required: true,
          collectionId: coffees.id,
          maxSelect: 1,
          cascadeDelete: true,
        },
        { name: "purchase_date", type: "date" },
        { name: "roast_date", type: "date" },
        { name: "size_g", type: "number", min: 0 },
        { name: "remaining_g", type: "number", min: 0 },
        { name: "price_eur", type: "number", min: 0 },
        { name: "status", type: "select", required: true, maxSelect: 1, values: ["active", "stock", "empty"] },
        { name: "notes", type: "text", max: 1000 },
        { name: "created", type: "autodate", onCreate: true, onUpdate: false },
        { name: "updated", type: "autodate", onCreate: true, onUpdate: true },
      ],
      indexes: [
        "CREATE INDEX idx_bags_coffee ON bags (coffee_id)",
        "CREATE INDEX idx_bags_status ON bags (status)",
      ],
    });
    app.save(bags);

    const brews = app.findCollectionByNameOrId("brews");
    brews.fields.add(
      new RelationField({ name: "bag_id", collectionId: bags.id, maxSelect: 1, cascadeDelete: false }),
    );
    brews.addIndex("idx_brews_bag", false, "bag_id", "");
    app.save(brews);

    // ------------------------------------------------------------ Daten umziehen
    const rows = arrayOf(
      new DynamicModel({
        id: "", name: "", roaster_name: "", roaster_id: "", origin_country: "", origin_region: "", altitude: "",
        process: "", roast_level: "", notes: "", external_source_id: "", image: "", is_favorite: false,
        purchase_date: "", roast_date: "", bag_size_g: 0, remaining_g: 0, price_eur: 0, status: "",
        created: "", updated: "",
      }),
    );
    app.db().newQuery(`
      SELECT id, name, roaster_name, roaster_id, origin_country, origin_region, altitude, process, roast_level,
             COALESCE(tasting_notes, '') AS notes, external_source_id, image, is_favorite, purchase_date, roast_date,
             bag_size_g, remaining_g, price_eur, status, created, updated
      FROM coffees ORDER BY created, rowid`).all(rows);

    const keepers = {};
    for (const c of rows) {
      const key = JSON.stringify([
        c.name, c.roaster_name, c.roaster_id, c.origin_country, c.origin_region, c.altitude,
        c.process, c.roast_level, c.notes, c.external_source_id,
      ]);
      let keeper = keepers[key];
      // Eine Kopie mit eigenem Foto wurde bewusst gepflegt und bleibt eigenständig.
      if (!keeper || c.image) keeper = keepers[key] = c;

      const bagId = $security.randomStringWithAlphabet(15, "abcdefghijklmnopqrstuvwxyz0123456789");
      app.db().newQuery(`
        INSERT INTO bags (id, coffee_id, purchase_date, roast_date, size_g, remaining_g, price_eur, status, notes, created, updated)
        VALUES ({:id}, {:coffee}, {:purchase}, {:roast}, {:size}, {:remaining}, {:price}, {:status}, '', {:created}, {:updated})`)
        .bind({
          id: bagId, coffee: keeper.id, purchase: c.purchase_date, roast: c.roast_date, size: c.bag_size_g,
          remaining: Math.max(0, c.remaining_g), price: c.price_eur, status: c.status || "active",
          created: c.created, updated: c.updated,
        }).execute();
      app.db().newQuery("UPDATE brews SET bag_id = {:bag}, coffee_id = {:coffee} WHERE coffee_id = {:old}")
        .bind({ bag: bagId, coffee: keeper.id, old: c.id }).execute();

      if (keeper.id !== c.id) {
        app.db().newQuery("UPDATE shopping_list SET coffee_id = {:coffee} WHERE coffee_id = {:old}")
          .bind({ coffee: keeper.id, old: c.id }).execute();
        if (c.is_favorite) {
          app.db().newQuery("UPDATE coffees SET is_favorite = TRUE WHERE id = {:id}").bind({ id: keeper.id }).execute();
        }
        app.db().newQuery("DELETE FROM coffees WHERE id = {:id}").bind({ id: c.id }).execute();
      }
    }

    const col = app.findCollectionByNameOrId("coffees");
    col.removeIndex("idx_coffees_status");
    for (const f of ["purchase_date", "roast_date", "bag_size_g", "remaining_g", "price_eur", "status"]) {
      col.fields.removeByName(f);
    }
    app.save(col);
  },
  (app) => {
    // Zurück: je Sorte wird die jüngste Packung wieder in die Sorte geschrieben.
    const col = app.findCollectionByNameOrId("coffees");
    col.fields.add(new DateField({ name: "purchase_date" }));
    col.fields.add(new DateField({ name: "roast_date" }));
    col.fields.add(new NumberField({ name: "bag_size_g", min: 0 }));
    col.fields.add(new NumberField({ name: "remaining_g" }));
    col.fields.add(new NumberField({ name: "price_eur", min: 0 }));
    col.fields.add(new SelectField({ name: "status", maxSelect: 1, values: ["active", "stock", "empty"] }));
    col.addIndex("idx_coffees_status", false, "status", "");
    app.save(col);
    app.db().newQuery(`
      UPDATE coffees SET (purchase_date, roast_date, bag_size_g, remaining_g, price_eur, status) =
        (SELECT purchase_date, roast_date, size_g, remaining_g, price_eur, status FROM bags
         WHERE bags.coffee_id = coffees.id ORDER BY created DESC LIMIT 1)
      WHERE EXISTS (SELECT 1 FROM bags WHERE bags.coffee_id = coffees.id)`).execute();
    const brews = app.findCollectionByNameOrId("brews");
    brews.removeIndex("idx_brews_bag");
    brews.fields.removeByName("bag_id");
    app.save(brews);
    app.delete(app.findCollectionByNameOrId("bags"));
  },
);
