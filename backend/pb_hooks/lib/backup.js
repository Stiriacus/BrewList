// JSON-Backup aller Daten: Export und Import.
// Fotos sind nicht enthalten, nur ihre Dateinamen; die App packt sie dazu.

const { RESTORE_FLAG } = require(`${__hooks}/lib/stock.js`);

const FORMAT = 2;

/** Reihenfolge so, dass Relationen beim Import schon existieren. */
const COLLECTIONS = ["roasters", "coffees", "bags", "recipes", "equipment", "maintenance", "brews", "stock_adjustments", "shopping_list", "app_settings"];

const plain = (record) => {
  const o = JSON.parse(JSON.stringify(record));
  delete o.collectionId;
  delete o.collectionName;
  return o;
};

function exportAll(app) {
  const out = { app: "BrewList", format: FORMAT, exported_at: new Date().toISOString() };
  for (const name of COLLECTIONS) {
    out[name] = app.findRecordsByFilter(name, "id != ''", "created", 0, 0).map(plain);
  }
  return out;
}

/** Backups vor der Trennung Sorte/Packung (Format 1): eine Packung je Sorte. */
function upgrade(data) {
  if (data.bags) return data;
  const bagId = (coffeeId) => $security.sha256(`bag:${coffeeId}`).slice(0, 15);
  const coffees = data.coffees || [];
  return {
    ...data,
    bags: coffees.map((c) => ({
      id: bagId(c.id), coffee_id: c.id, purchase_date: c.purchase_date, roast_date: c.roast_date,
      size_g: c.bag_size_g, remaining_g: Math.max(0, c.remaining_g || 0), price_eur: c.price_eur,
      status: c.status || "active",
    })),
    brews: (data.brews || []).map((b) => ({
      ...b, bag_id: bagId(b.coffee_id), stock_deducted_g: b.stock_deducted_g ?? b.dose_g,
    })),
  };
}

function find(app, collection, id) {
  try {
    return app.findRecordById(collection, id);
  } catch (_) {
    return null;
  }
}

/**
 * Spielt ein Backup ein. Einträge mit gleicher ID werden überschrieben.
 * `replace` entfernt zusätzlich alles, was nicht im Backup steht.
 * Läuft in einer Transaktion: Bei einem Fehler bleibt alles beim Alten.
 */
function importAll(app, input, replace) {
  if (!input || input.app !== "BrewList" || !Array.isArray(input.coffees)) {
    throw new BadRequestError("Not a BrewList backup.");
  }
  if (input.format > FORMAT) throw new BadRequestError("Backup was created by a newer version of BrewList.");
  const data = upgrade(input);
  const result = { imported: {}, skipped: 0, removed: 0 };

  app.runInTransaction((tx) => {
    if (replace) {
      for (const name of [...COLLECTIONS].reverse()) {
        if (!Array.isArray(data[name])) continue; // älteres Backup kennt den Bereich nicht
        const keep = new Set(data[name].map((r) => r.id));
        for (const rec of tx.findRecordsByFilter(name, "id != ''", "", 0, 0)) {
          if (keep.has(rec.id)) continue;
          // Kann durch das Löschen der Sorte schon weg sein.
          const current = find(tx, name, rec.id);
          if (current) {
            tx.delete(current);
            result.removed++;
          }
        }
      }
    }

    for (const name of COLLECTIONS) {
      const collection = tx.findCollectionByNameOrId(name);
      const fields = [];
      for (const f of collection.fields) {
        fields.push({
          name: f.name, type: f.type(), required: !!f.required,
          target: f.type() === "relation" ? f.collectionId : "",
        });
      }
      let count = 0;
      for (const row of data[name] || []) {
        const existing = row.id ? find(tx, name, row.id) : null;
        const rec = existing || new Record(collection);
        if (!existing && row.id) rec.set("id", row.id);
        let ok = true;
        for (const f of fields) {
          if (!(f.name in row) || f.name === "id" || f.type === "file") continue;
          let value = row[f.name];
          if (f.type === "autodate") {
            if (!existing && value) rec.setRaw(f.name, new DateTime(value));
            continue;
          }
          if (f.type === "relation") {
            const ids = (Array.isArray(value) ? value : [value]).filter((id) => id && find(tx, f.target, id));
            if (!ids.length && f.required) ok = false;
            value = Array.isArray(value) ? ids : ids[0] || "";
          }
          rec.set(f.name, value);
        }
        if (!ok) {
          result.skipped++;
          continue;
        }
        rec.set(RESTORE_FLAG, true);
        tx.save(rec);
        count++;
      }
      result.imported[name] = count;
    }
  });
  return result;
}

module.exports = { COLLECTIONS, exportAll, importAll, plain };
