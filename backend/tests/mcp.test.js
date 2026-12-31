const test = require("node:test");
const assert = require("node:assert/strict");
const { startServer } = require("./server.js");

const KEY = "test-key-0123456789abcdef";
const day = (offset) => new Date(Date.now() + offset * 86400000).toISOString().slice(0, 10);

function client(s) {
  let id = 0;
  const rpc = async (method, params) => s.api("POST", "/api/mcp", { jsonrpc: "2.0", id: ++id, method, params });
  const raw = async (name, args) => (await rpc("tools/call", { name, arguments: args })).result;
  const call = async (name, args = {}) => {
    const r = await raw(name, args);
    if (r.isError) throw new Error(r.content[0].text);
    return JSON.parse(r.content[0].text);
  };
  return { rpc, raw, call };
}

test("MCP: Protokoll", async (t) => {
  const s = await startServer({ env: { BREWLIST_PASSWORD: "", BREWLIST_API_KEY: "" } });
  t.after(() => s.stop());
  const { rpc } = client(s);
  const post = (body, headers = {}) => fetch(`${s.base}/api/mcp`, { method: "POST", body, headers: { "content-type": "application/json", ...headers } });

  const init = (await rpc("initialize", { protocolVersion: "2025-06-18", capabilities: {}, clientInfo: { name: "t", version: "1" } })).result;
  assert.equal(init.protocolVersion, "2025-06-18");
  assert.equal(init.serverInfo.name, "brewlist");
  assert.equal((await rpc("initialize", { protocolVersion: "1999-01-01" })).result.protocolVersion, "2025-11-25");
  assert.deepEqual((await rpc("ping")).result, {});
  assert.equal((await rpc("gibt/es/nicht")).error.code, -32601);
  assert.equal((await rpc("tools/call", { name: "nope" })).error.code, -32602);
  const { tools } = (await rpc("tools/list")).result;
  for (const x of tools) {
    assert.equal(x.inputSchema.type, "object");
    assert.ok(x.description && x.annotations);
  }

  const note = await post('{"jsonrpc":"2.0","method":"notifications/initialized"}');
  assert.deepEqual([note.status, await note.text()], [202, ""]);
  assert.equal((await post("kaputt")).status, 400);
  assert.equal((await post('{"jsonrpc":"2.0","id":1,"method":"ping"}', { "mcp-protocol-version": "1.0" })).status, 400);
  assert.equal((await post('{"jsonrpc":"2.0","id":1,"method":"ping"}', { origin: "https://boese.example" })).status, 403);
  assert.equal((await post('{"jsonrpc":"2.0","id":1,"method":"ping"}', { origin: "http://127.0.0.1:8080" })).status, 200);
  assert.equal((await (await post('[{"jsonrpc":"2.0","id":1,"method":"ping"},{"jsonrpc":"2.0","id":2,"method":"ping"}]')).json()).length, 2);
  assert.equal((await fetch(`${s.base}/api/mcp`)).status, 405);
});

test("MCP und API: nur mit Schlüssel", async (t) => {
  const s = await startServer({ env: { BREWLIST_PASSWORD: "", BREWLIST_API_KEY: KEY } });
  t.after(() => s.stop());
  const { rpc, call } = client(s);
  await assert.rejects(rpc("tools/list"), { status: 401 });
  await assert.rejects(s.api("GET", "/api/brewlist/overview"), { status: 401 });
  await assert.rejects(s.api("GET", "/api/brewlist/statistics"), { status: 401 });
  await assert.rejects(s.api("POST", "/api/brewlist/recipes/import", {}), { status: 401 });
  s.headers.authorization = `Bearer ${KEY}`;
  assert.deepEqual((await call("get_overview")).bags, []);
  // Kein Umweg zu den Konten.
  await assert.rejects(call("list_records", { collection: "app_users" }), /must be one of/);
  await assert.rejects(call("list_records", { collection: "coffees", filter: '@collection.app_users.password ~ "a"' }), /not allowed/);
});

test("MCP: Werkzeuge", async (t) => {
  const s = await startServer({ env: { BREWLIST_PASSWORD: "", BREWLIST_API_KEY: "" } });
  t.after(() => s.stop());
  const { call, raw } = client(s);

  await t.test("Kaffee mit Packung anlegen, Rösterei wird verknüpft", async () => {
    const roaster = await call("create_record", { collection: "roasters", data: { name: "Nordlicht" } });
    const r = await call("add_coffee", { name: "Yirgacheffe", roaster_name: "nordlicht", roast_level: "light", tasting_notes: ["Jasmin"], bag: { size_g: 250, roast_date: day(-20), price_eur: 14.5 } });
    assert.equal(r.coffee.roaster_id, roaster.id);
    assert.deepEqual([r.bag.remaining_g, r.bag.status, r.bag.purchase_date.slice(0, 10)], [250, "stock", day(0)]);
    // Schlägt die Packung fehl, bleibt auch keine Sorte zurück.
    await assert.rejects(call("add_coffee", { name: "Halb", bag: { size_g: 0 } }), /size_g/);
    assert.equal((await s.list("coffees")).length, 1);
  });

  await t.test("Brühung mit Rezept: Werte ergänzt, Bestand gebucht", async () => {
    const r = await call("log_brew", { coffee: "yirga", recipe: "Hoffmann 1-Cup", rating: 4, tds_pct: 1.4 });
    assert.deepEqual([r.brew.method, r.brew.dose_g, r.brew.water_g, r.brew.brew_time_sec, r.brew.water_temp_c], ["v60", 15, 250, 180, 96]);
    assert.ok(r.brew.extraction_pct > 18);
    assert.deepEqual([r.bag.remaining_g, r.bag.status], [235, "active"]);
    await call("delete_record", { collection: "brews", id: r.brew.id });
    assert.equal((await call("get_overview")).bags[0].remaining_g, 250);
    const e = await call("log_brew", { coffee: "yirga", method: "espresso", dose_g: 400 });
    assert.equal(e.brew.water_g, 800);
    assert.match(e.warning, /250 g/);
    await call("delete_record", { collection: "brews", id: e.brew.id });
  });

  await t.test("Einstellungen liefern Standardwerte", async () => {
    await call("update_settings", { default_method: "chemex", default_dose_g: 30, default_grinder: "C40" });
    await call("update_settings", { default_ratio: 15 });
    const { brew } = await call("log_brew", { coffee: "yirga" });
    assert.deepEqual([brew.method, brew.dose_g, brew.water_g, brew.grinder], ["chemex", 30, 450, "C40"]);
    assert.equal((await call("get_overview")).settings.default_grinder, "C40");
  });

  await t.test("Bestand, Einfrieren, Frische", async () => {
    const r = await call("adjust_stock", { coffee: "yirga", amount_g: 20, reason: "gifted" });
    assert.equal(r.bag.remaining_g, 200);
    let [bag] = (await call("get_overview")).bags;
    assert.deepEqual([bag.freshness.stage, bag.freshness.age_days], ["peak", 20]);
    await call("set_bag_state", { bag_id: bag.bag_id, action: "freeze" });
    [bag] = (await call("get_overview")).bags;
    assert.equal(bag.freshness.stage, "frozen");
    await call("set_bag_state", { bag_id: bag.bag_id, action: "thaw" });
    for (const [offset, stage] of [[-5, "resting"], [-60, "fading"], [-120, "old"]]) {
      await call("update_record", { collection: "bags", id: bag.bag_id, data: { roast_date: day(offset) } });
      assert.equal((await call("get_overview")).bags[0].freshness.stage, stage);
    }
    await call("set_bag_state", { bag_id: bag.bag_id, action: "empty" });
    assert.deepEqual((await call("get_overview")).bags, []);
    await assert.rejects(call("adjust_stock", { coffee: "yirga", amount_g: 5, reason: "gifted" }), /no bag/);
    assert.equal((await call("add_bag", { coffee: "Yirgacheffe", size_g: 500 })).bag.remaining_g, 500);
  });

  await t.test("Wartung nach Tagen und Brühungen", async () => {
    const g = await call("create_record", { collection: "equipment", data: { name: "C40", type: "grinder" } });
    await call("create_record", { collection: "maintenance", data: { equipment_id: g.id, title: "Reinigen", interval_brews: 1, interval_days: 30, last_done_at: `${day(-10)} 00:00:00.000Z` } });
    const [m] = (await call("get_overview")).maintenance;
    assert.deepEqual([m.due, m.days_left, m.brews_left], [true, 20, 0]);
    assert.equal((await call("complete_maintenance", { task: "reinigen" })).task.due, false);
    const { brew } = await call("log_brew", { coffee: "yirga", equipment: ["c40"], grinder: "" });
    assert.deepEqual(brew.equipment_ids, [g.id]);
    assert.equal((await call("get_overview")).maintenance[0].due, true);
  });

  await t.test("Statistik, auch per REST", async () => {
    const all = await call("get_statistics");
    assert.deepEqual([all.brews, all.coffee_used_g, all.purchases.bags, all.purchases.spent_eur], [2, 60, 2, 14.5]);
    assert.equal((await call("get_statistics", { from: day(1) })).brews, 0);
    assert.deepEqual(await s.api("GET", `/api/brewlist/statistics?to=${day(1)}`), all);
    assert.equal((await s.api("GET", "/api/brewlist/overview")).bags.length, 1);
    await assert.rejects(call("get_statistics", { from: "gestern" }), /from must be a date/i);
  });

  await t.test("Rezepte", async () => {
    const schema = await call("export_recipe", { recipe: "Chemex", language: "de" });
    assert.equal(schema["@type"], "Recipe");
    const before = (await s.list("recipes")).length;
    await call("import_recipes", { text: JSON.stringify(schema), dry_run: true });
    assert.equal((await s.list("recipes")).length, before);
    await call("import_recipes", { text: JSON.stringify(schema) });
    assert.equal((await s.list("recipes")).length, before + 1);
    assert.match((await raw("export_recipe", { recipe: "French Press", format: "html" })).content[0].text, /^<!doctype html>/);
  });

  await t.test("Datensätze: Felder beschreiben, filtern, blättern", async () => {
    const d = await call("describe_collections", { collection: "brews" });
    assert.equal(d.brews.find((f) => f.name === "coffee_id").references, "coffees");
    assert.equal(d.brews.find((f) => f.name === "extraction_pct").read_only, true);
    const r = await call("list_records", { collection: "brews", filter: 'coffee_id.name ~ "yirga"', sort: "-brewed_at", limit: 1 });
    assert.deepEqual([r.records.length, r.has_more], [1, true]);
    assert.equal((await call("list_records", { collection: "brews", limit: 1, offset: 1 })).has_more, false);
  });

  await t.test("Fehler sagen, was zu tun ist", async () => {
    await call("add_coffee", { name: "Yirga Natural" });
    const cases = [
      ["log_brew", {}, /"coffee" is required/],
      ["log_brew", { coffee: "yirga" }, /ambiguous.*Yirgacheffe/],
      ["log_brew", { coffee: "xyz" }, /Available: Yirgacheffe/],
      ["log_brew", { coffee: "Yirgacheffe", dose_g: "18" }, /dose_g: must be of type number/],
      ["log_brew", { coffee: "Yirgacheffe", rating: 9 }, /at most 5/],
      ["log_brew", { coffee: "Yirgacheffe", temp: 90 }, /unknown argument "temp"/],
      ["create_record", { collection: "coffees", data: { nam: "x" } }, /Writable in coffees: name/],
      ["create_record", { collection: "coffees", data: {} }, /name/],
      ["get_record", { collection: "coffees", id: "nope" }, /No record/],
      ["list_records", { collection: "coffees", filter: "((" }, /./],
    ];
    for (const [name, args, message] of cases) await assert.rejects(call(name, args), message);
  });
});
