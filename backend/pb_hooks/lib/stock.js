// Bestandslogik: Brühungen ziehen ihre Dosis von `bags.remaining_g` ab.
// Läuft auf dem Server, damit App, REST-API und MCP dasselbe Ergebnis liefern.

const round1 = (v) => Math.round(v * 10) / 10;

/**
 * Neuer Stand einer Packung, wenn `refund` zurückgebucht und `want` entnommen wird.
 * Es wird nie mehr abgezogen als da ist; `taken` ist die tatsächliche Menge.
 */
function move(bag, refund, want) {
  const available = Math.max(0, bag.remaining + refund);
  const taken = round1(Math.min(Math.max(0, want), available));
  const remaining = round1(available - taken);
  let status = bag.status;
  // Eine Entnahme aus dem Vorrat öffnet die Packung.
  if (want > 0 && status === "stock") status = "active";
  // Kommt Bestand zurück, wird eine leere Packung wieder aktiv.
  if (status === "empty" && remaining > bag.remaining && remaining > 0) status = "active";
  return { remaining, status, taken };
}

/**
 * Packung, aus der als Nächstes gebrüht wird: offene vor verschlossenen,
 * jeweils die älteste Röstung zuerst. Eingefrorene kommen erst dran, wenn
 * sonst nichts mehr da ist. `bags` muss nach Röstdatum sortiert sein.
 */
function choose(bags) {
  const full = bags.filter((b) => b.remaining > 0);
  const ready = full.some((b) => !b.frozen) ? full.filter((b) => !b.frozen) : full;
  return (
    ready.find((b) => b.status === "active") ||
    ready.find((b) => b.status === "stock") ||
    bags.find((b) => b.status === "active") ||
    null
  );
}

function pickBagId(app, coffeeId) {
  const recs = app.findRecordsByFilter(
    "bags", "coffee_id = {:c} && status != 'empty'", "roast_date,purchase_date,created", 0, 0, { c: coffeeId });
  const best = choose(recs.map((r) => ({
    id: r.id, status: r.getString("status"), remaining: r.getFloat("remaining_g"),
    frozen: !!r.getString("frozen_at"),
  })));
  return best ? best.id : "";
}

function findBag(app, id) {
  if (!id) return null;
  try {
    return app.findRecordById("bags", id);
  } catch (_) {
    return null; // Packung gelöscht
  }
}

/** Bucht auf eine Packung und liefert die entnommene Menge. */
function book(app, bagId, refund, want) {
  const rec = findBag(app, bagId);
  if (!rec) return 0;
  const r = move({ remaining: rec.getFloat("remaining_g"), status: rec.getString("status") }, refund, want);
  if (r.remaining !== rec.getFloat("remaining_g") || r.status !== rec.getString("status")) {
    rec.set("remaining_g", r.remaining);
    rec.set("status", r.status);
    app.save(rec);
  }
  return r.taken;
}

/** Wird vom Backup-Import gesetzt: Bestände stehen dann schon im Backup. */
const RESTORE_FLAG = "@restore";
const isRestore = (record) => !!record.get(RESTORE_FLAG);

function assertBagMatches(app, bagId, coffeeId) {
  const bag = findBag(app, bagId);
  if (!bag || bag.getString("coffee_id") !== coffeeId) {
    throw new BadRequestError("bag_id does not belong to coffee_id.");
  }
}

function onBrewCreate(app, brew) {
  if (isRestore(brew)) return;
  const coffeeId = brew.getString("coffee_id");
  if (brew.getString("bag_id")) assertBagMatches(app, brew.getString("bag_id"), coffeeId);
  else brew.set("bag_id", pickBagId(app, coffeeId));
  brew.set("stock_deducted_g", book(app, brew.getString("bag_id"), 0, brew.getFloat("dose_g")));
}

function onBrewUpdate(app, brew) {
  if (isRestore(brew)) return;
  const old = brew.original();
  const coffeeId = brew.getString("coffee_id");
  const oldBag = old.getString("bag_id");
  const oldDeducted = old.getFloat("stock_deducted_g");
  const coffeeChanged = coffeeId !== old.getString("coffee_id");
  const bagChanged = brew.getString("bag_id") !== oldBag;
  // Nie vom Client übernehmen – die Menge wird hier verwaltet.
  brew.set("stock_deducted_g", oldDeducted);
  if (!coffeeChanged && !bagChanged && brew.getFloat("dose_g") === old.getFloat("dose_g")) return;

  if (coffeeChanged && !bagChanged) brew.set("bag_id", pickBagId(app, coffeeId));
  const newBag = brew.getString("bag_id");
  if (newBag && newBag !== oldBag) assertBagMatches(app, newBag, coffeeId);

  if (newBag === oldBag) {
    brew.set("stock_deducted_g", book(app, newBag, oldDeducted, brew.getFloat("dose_g")));
  } else {
    book(app, oldBag, oldDeducted, 0);
    brew.set("stock_deducted_g", book(app, newBag, 0, brew.getFloat("dose_g")));
  }
}

function onBrewDelete(app, brew) {
  book(app, brew.getString("bag_id"), brew.getFloat("stock_deducted_g"), 0);
}

const DAY = 24 * 60 * 60 * 1000;

/**
 * Regeln beim Ändern einer Packung: „leer“ setzt 0 g und beendet das
 * Einfrieren; beim Auftauen zählt die Gefrierzeit nicht als Alterung.
 */
function onBagUpdate(bag) {
  if (isRestore(bag)) return;
  const old = bag.original();
  if (bag.getString("status") === "empty") {
    if (old.getString("status") !== "empty") bag.set("remaining_g", 0);
    bag.set("frozen_at", "");
  }
  const frozenAt = old.getString("frozen_at");
  if (frozenAt && !bag.getString("frozen_at") && bag.getFloat("frozen_days") === old.getFloat("frozen_days")) {
    const days = Math.max(0, (Date.now() - new Date(frozenAt.replace(" ", "T")).getTime()) / DAY);
    bag.set("frozen_days", round1(old.getFloat("frozen_days") + days));
  }
}

/** Führt `fn(txApp)` und danach das Speichern in einer Transaktion aus. */
function inTransaction(e, fn) {
  const original = e.app;
  try {
    original.runInTransaction((tx) => {
      e.app = tx;
      fn(tx);
      e.next();
    });
  } finally {
    e.app = original;
  }
}

module.exports = {
  move, choose, round1, pickBagId, findBag, book, isRestore, RESTORE_FLAG,
  assertBagMatches, onBrewCreate, onBrewUpdate, onBrewDelete, onBagUpdate, inTransaction,
};
