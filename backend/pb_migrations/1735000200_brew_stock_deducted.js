/// <reference path="../pb_data/types.d.ts" />

// Speichert pro Brühung die tatsächlich vom Bestand abgezogene Menge.
// Bearbeiten/Löschen bucht genau diese Menge zurück (kein Kaffee aus dem
// Nichts, wenn die Dosis größer war als der Restbestand).
migrate(
  (app) => {
    const brews = app.findCollectionByNameOrId("brews");
    brews.fields.add(new NumberField({ name: "stock_deducted_g", min: 0 }));
    app.save(brews);

    // Bestehende Brühungen: bisher wurde die volle Dosis gebucht.
    app.db().newQuery("UPDATE brews SET stock_deducted_g = dose_g").execute();

    // Preset-Ratio 1:16,7 → 1:16,67 (250 g statt 251 g Wasser bei 15 g).
    app.db()
      .newQuery("UPDATE recipes SET default_ratio = 16.67 WHERE is_preset = TRUE AND default_ratio = 16.7")
      .execute();
  },
  (app) => {
    const brews = app.findCollectionByNameOrId("brews");
    brews.fields.removeByName("stock_deducted_g");
    app.save(brews);
  },
);
