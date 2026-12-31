// Brüh-Kennzahlen, gleich gerechnet wie in der App (lib/core/brew_math.dart).

const round = (v, d) => Math.round(v * 10 ** d) / 10 ** d;

/** So viel Wasser bleibt je Gramm Kaffee im Filter hängen. */
const ABSORPTION = 2;

/** Getränkemenge: gemessen, sonst Espresso-Ertrag bzw. Wasser minus Rest im Kaffeemehl. */
function beverage({ method, dose, water, beverage: measured }) {
  if (measured > 0) return measured;
  return method === "espresso" ? water : Math.max(0, water - ABSORPTION * dose);
}

/** Extraktion in Prozent: gelöster Kaffee im Getränk bezogen auf die Dosis. */
function extraction(b) {
  if (!(b.tds > 0) || !(b.dose > 0)) return 0;
  return round((b.tds * beverage(b)) / b.dose, 1);
}

/** Abgeleitete Felder einer Brühung (unabhängig davon, was der Client schickt). */
function derive(rec) {
  const dose = rec.getFloat("dose_g");
  const water = rec.getFloat("water_g");
  rec.set("ratio", dose > 0 ? round(water / dose, 2) : 0);
  rec.set("extraction_pct", extraction({
    method: rec.getString("method"), dose, water, tds: rec.getFloat("tds_pct"), beverage: rec.getFloat("beverage_g"),
  }));
}

module.exports = { extraction, beverage, derive };
