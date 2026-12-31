const test = require("node:test");
const assert = require("node:assert/strict");
const { startServer } = require("./server.js");

test("Equipment und Wartung", async (t) => {
  const s = await startServer();
  t.after(() => s.stop());
  const grinder = await s.create("equipment", { name: "C40", type: "grinder" });
  const kettle = await s.create("equipment", { name: "Kessel", type: "kettle" });
  const task = await s.create("maintenance", { equipment_id: grinder.id, title: "Reinigen", interval_brews: 50 });
  const coffee = await s.create("coffees", { name: "A" });
  const brew = await s.create("brews", { coffee_id: coffee.id, method: "v60", dose_g: 15, brewed_at: new Date().toISOString(), equipment_ids: [grinder.id, kettle.id] });

  assert.ok(Date.now() - new Date(task.last_done_at) < 60000);

  await t.test("Backup enthält Geräte, Aufgaben und Zuordnung", async () => {
    const data = await s.api("GET", "/api/brewlist/export");
    await s.remove("equipment", grinder.id);
    assert.equal((await s.list("maintenance")).length, 0);
    assert.deepEqual((await s.get("brews", brew.id)).equipment_ids, [kettle.id]);
    await s.api("POST", "/api/brewlist/import?mode=replace", data);
    assert.deepEqual((await s.get("brews", brew.id)).equipment_ids, [grinder.id, kettle.id]);
    assert.equal((await s.list("maintenance"))[0].last_done_at, task.last_done_at);
  });
});
