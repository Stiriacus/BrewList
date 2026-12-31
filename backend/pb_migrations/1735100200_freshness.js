/// <reference path="../pb_data/types.d.ts" />

// Einfrieren je Packung und eigenes Trinkfenster je Sorte (Tage nach Röstung,
// 0 = Standard nach Röstgrad).
migrate(
  (app) => {
    const bags = app.findCollectionByNameOrId("bags");
    bags.fields.add(new DateField({ name: "frozen_at" }));
    bags.fields.add(new NumberField({ name: "frozen_days", min: 0 }));
    app.save(bags);

    const coffees = app.findCollectionByNameOrId("coffees");
    coffees.fields.add(new NumberField({ name: "peak_from_days", min: 0, onlyInt: true }));
    coffees.fields.add(new NumberField({ name: "peak_to_days", min: 0, onlyInt: true }));
    app.save(coffees);
  },
  (app) => {
    const bags = app.findCollectionByNameOrId("bags");
    for (const f of ["frozen_at", "frozen_days"]) bags.fields.removeByName(f);
    app.save(bags);
    const coffees = app.findCollectionByNameOrId("coffees");
    for (const f of ["peak_from_days", "peak_to_days"]) coffees.fields.removeByName(f);
    app.save(coffees);
  },
);
