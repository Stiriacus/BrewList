const test = require("node:test");
const assert = require("node:assert/strict");
const { startServer } = require("./server.js");

const EXPORT = "/api/brewlist/export";
const strip = (d) => JSON.parse(JSON.stringify({ ...d, exported_at: 0 }, (k, v) => (k === "updated" ? undefined : v)));

test("Backup", async (t) => {
  const s = await startServer();
  t.after(() => s.stop());
  const coffee = await s.create("coffees", { name: "Kenia", tasting_notes: ["Beere"] });
  const bag = await s.create("bags", { coffee_id: coffee.id, size_g: 250, status: "active", price_eur: 12 });
  const brew = await s.create("brews", { coffee_id: coffee.id, dose_g: 15, water_g: 250, brewed_at: "2026-12-01 08:00:00Z" });
  await s.create("shopping_list", { coffee_name: "Kenia", coffee_id: coffee.id });
  const backup = await s.api("GET", EXPORT);

  await t.test("in eine leere Instanz: identische Daten, Bestand nicht doppelt abgezogen", async () => {
    const other = await startServer();
    try {
      const r = await other.api("POST", "/api/brewlist/import?mode=replace", backup);
      assert.equal(r.imported.brews, 1);
      assert.deepEqual(strip(await other.api("GET", EXPORT)), strip(backup));
      assert.equal((await other.get("bags", bag.id)).remaining_g, 235);
      await other.remove("brews", brew.id);
      assert.equal((await other.get("bags", bag.id)).remaining_g, 250);
    } finally {
      await other.stop();
    }
  });

  await t.test("merge behält Neues, replace entfernt es", async () => {
    const extra = await s.create("coffees", { name: "Neu" });
    await s.update("coffees", coffee.id, { name: "Geändert" });
    await s.api("POST", "/api/brewlist/import", backup);
    assert.equal((await s.get("coffees", coffee.id)).name, "Kenia");
    assert.equal((await s.get("coffees", extra.id)).name, "Neu");
    const r = await s.api("POST", "/api/brewlist/import?mode=replace", backup);
    assert.equal(r.removed, 1);
    assert.deepEqual(strip(await s.api("GET", EXPORT)), strip(backup));
  });

  await t.test("Backup der alten Version (ohne Packungen)", async () => {
    const old = {
      app: "BrewList", version: "1.0.0",
      coffees: [{ id: "alt000000000001", name: "Alt", bag_size_g: 500, remaining_g: 100, price_eur: 20, status: "active", roast_date: "2026-11-01T00:00:00.000Z" }],
      brews: [{ id: "alt000000000002", coffee_id: "alt000000000001", recipe_id: "gibtsnicht00000", brewed_at: "2026-11-05T08:00:00.000Z", dose_g: 18, water_g: 300 }],
    };
    await s.api("POST", "/api/brewlist/import", old);
    await s.api("POST", "/api/brewlist/import", old); // zweimal: keine Dubletten
    const bags = await s.list("bags", "&filter=" + encodeURIComponent("coffee_id='alt000000000001'"));
    assert.equal(bags.length, 1);
    assert.equal(bags[0].remaining_g, 100);
    const b = await s.get("brews", "alt000000000002");
    assert.deepEqual([b.bag_id, b.recipe_id, b.stock_deducted_g], [bags[0].id, "", 18]);
  });

  await t.test("Fehler: fremde Datei, neuere Version, ungültige Daten ändern nichts", async () => {
    const before = strip(await s.api("GET", EXPORT));
    await assert.rejects(s.api("POST", "/api/brewlist/import", { foo: 1 }), { status: 400 });
    await assert.rejects(s.api("POST", "/api/brewlist/import", { ...backup, format: 99 }), { status: 400 });
    const broken = { ...backup, coffees: [{ id: "neu000000000001", name: "X" }, { id: "neu000000000002", name: "" }] };
    await assert.rejects(s.api("POST", "/api/brewlist/import?mode=replace", broken));
    assert.deepEqual(strip(await s.api("GET", EXPORT)), before);
  });
});
