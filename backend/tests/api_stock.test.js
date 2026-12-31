const test = require("node:test");
const assert = require("node:assert/strict");
const { startServer } = require("./server.js");

test("Bestand über die REST-API", async (t) => {
  const s = await startServer();
  t.after(() => s.stop());
  const now = new Date().toISOString();
  const brew = (coffee, dose, more = {}) => s.create("brews", { coffee_id: coffee.id, dose_g: dose, water_g: 250, brewed_at: now, ...more });
  const left = async (bag) => (await s.get("bags", bag.id)).remaining_g;

  const coffee = await s.create("coffees", { name: "Kenia" });
  const old = await s.create("bags", { coffee_id: coffee.id, size_g: 250, remaining_g: 20, status: "active", roast_date: "2026-11-01 00:00:00Z" });
  const fresh = await s.create("bags", { coffee_id: coffee.id, size_g: 500, roast_date: "2026-12-01 00:00:00Z" });

  await t.test("neue Packung ist voll und im Vorrat", () => {
    assert.equal(fresh.remaining_g, 500);
    assert.equal(fresh.status, "stock");
  });

  await t.test("Brühung wählt die offene Packung, danach öffnet sie den Vorrat", async () => {
    const a = await brew(coffee, 15);
    assert.equal(a.bag_id, old.id);
    assert.equal(a.stock_deducted_g, 15);
    const b = await brew(coffee, 15); // nur noch 5 g da
    assert.equal(b.stock_deducted_g, 5);
    assert.equal(await left(old), 0);
    const c = await brew(coffee, 15);
    assert.equal(c.bag_id, fresh.id);
    assert.equal((await s.get("bags", fresh.id)).status, "active");
    assert.equal(await left(fresh), 485);
    await s.remove("brews", b.id);
    assert.equal(await left(old), 5, "nur die abgezogenen 5 g kommen zurück");
    await s.remove("brews", c.id);
    assert.equal(await left(fresh), 500);
  });

  await t.test("Bearbeiten: Dosis, Packung, Sorte; gefälschter Abzug wird ignoriert", async () => {
    const b = await brew(coffee, 20, { bag_id: fresh.id, stock_deducted_g: 999 });
    assert.equal(b.stock_deducted_g, 20);
    await s.update("brews", b.id, { dose_g: 18, stock_deducted_g: 1 });
    assert.equal(await left(fresh), 482);
    await s.update("brews", b.id, { notes: "x", stock_deducted_g: 1 });
    assert.equal((await s.get("brews", b.id)).stock_deducted_g, 18);
    const other = await s.create("coffees", { name: "Brasilien" });
    const bag = await s.create("bags", { coffee_id: other.id, size_g: 100 });
    const moved = await s.update("brews", b.id, { coffee_id: other.id });
    assert.equal(moved.bag_id, bag.id);
    assert.equal(await left(fresh), 500);
    assert.equal(await left(bag), 82);
    await s.remove("coffees", other.id);
    await assert.rejects(s.get("brews", b.id), { status: 404 });
  });

  await t.test("fremde Packung wird abgelehnt, ohne etwas zu buchen", async () => {
    const other = await s.create("coffees", { name: "Fremd" });
    await assert.rejects(brew(other, 15, { bag_id: fresh.id }), { status: 400 });
    assert.equal(await left(fresh), 500);
  });

  await t.test("ungültige Brühung ändert den Bestand nicht", async () => {
    await assert.rejects(brew(coffee, 15, { bag_id: fresh.id, rating: 9 }), { status: 400 });
    assert.equal(await left(fresh), 500);
  });

  await t.test("Packung löschen behält die Brühung, „leer“ setzt 0 g", async () => {
    const bag = await s.create("bags", { coffee_id: coffee.id, size_g: 100, status: "active" });
    const b = await brew(coffee, 10, { bag_id: bag.id });
    assert.equal((await s.update("bags", bag.id, { status: "empty" })).remaining_g, 0);
    const before = await left(fresh);
    await s.remove("bags", bag.id);
    assert.equal((await s.get("brews", b.id)).bag_id, "");
    assert.equal(await left(fresh), before);
  });

  await t.test("Einfrieren: gefrorene Packung zuletzt, Auftauen zählt die Zeit", async () => {
    const c = await s.create("coffees", { name: "Gefroren" });
    const day = 24 * 3600 * 1000;
    const iso = (d) => new Date(Date.now() - d * day).toISOString();
    const frozen = await s.create("bags", { coffee_id: c.id, size_g: 100, roast_date: iso(60), status: "active", frozen_at: iso(20) });
    const fresh = await s.create("bags", { coffee_id: c.id, size_g: 20, roast_date: iso(10) });
    const brew = () => s.create("brews", { coffee_id: c.id, dose_g: 20, method: "v60", brewed_at: iso(0) });
    assert.equal((await brew()).bag_id, fresh.id);
    assert.equal((await brew()).bag_id, frozen.id);

    let b = await s.update("bags", frozen.id, { frozen_at: "" });
    assert.equal(b.frozen_days, 20);
    b = await s.update("bags", frozen.id, { frozen_at: iso(5) });
    assert.equal(b.frozen_days, 20);
    b = await s.update("bags", frozen.id, { status: "empty" });
    assert.deepEqual([b.frozen_at, b.frozen_days, b.remaining_g], ["", 25, 0]);
  });

  await t.test("Änderungen ohne Brühung: buchen, ändern, löschen, höchstens der Rest", async () => {
    const c = await s.create("coffees", { name: "Korrektur" });
    const bag = await s.create("bags", { coffee_id: c.id, size_g: 100 });
    const state = async () => {
      const b = await s.get("bags", bag.id);
      return [b.remaining_g, b.status];
    };
    const add = (amount_g, reason) => s.create("stock_adjustments", { bag_id: bag.id, amount_g, reason });

    const spilled = await add(12.5, "spilled");
    assert.deepEqual(await state(), [87.5, "stock"]);
    await add(20, "dial_in");
    assert.deepEqual(await state(), [67.5, "active"]);
    await s.update("stock_adjustments", spilled.id, { amount_g: 10 });
    assert.deepEqual(await state(), [70, "active"]);
    await add(-5, "correction");
    assert.deepEqual(await state(), [75, "active"]);

    const gift = await add(500, "gifted");
    assert.equal(gift.amount_g, 75);
    assert.deepEqual(await state(), [0, "empty"]);
    await assert.rejects(add(5, "spilled"), { status: 400 });
    await s.remove("stock_adjustments", gift.id);
    assert.deepEqual(await state(), [75, "active"]);

    await s.remove("bags", bag.id);
    assert.equal((await s.list("stock_adjustments")).length, 0);
  });

  await t.test("Ratio und Extraktion rechnet der Server", async () => {
    const c = await s.create("coffees", { name: "Messwerte" });
    const brew = (b) => s.create("brews", { coffee_id: c.id, brewed_at: new Date().toISOString(), ...b });
    const filter = await brew({ method: "v60", dose_g: 15, water_g: 250, tds_pct: 1.35, ratio: 99, extraction_pct: 99 });
    assert.deepEqual([filter.ratio, filter.extraction_pct], [16.67, 19.8]);
    assert.equal((await s.update("brews", filter.id, { beverage_g: 210 })).extraction_pct, 18.9);
    const espresso = await brew({ method: "espresso", dose_g: 18, water_g: 36, tds_pct: 9.5, pressure_bar: 9, preinfusion_sec: 6 });
    assert.deepEqual([espresso.extraction_pct, espresso.pressure_bar, espresso.preinfusion_sec], [19, 9, 6]);
    assert.equal((await brew({ method: "v60", dose_g: 15, water_g: 250 })).extraction_pct, 0);
  });
});
