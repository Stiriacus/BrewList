const test = require("node:test");
const assert = require("node:assert/strict");
const { startServer } = require("./server.js");

test("Einstellungen: genau ein Eintrag, im Backup enthalten", async (t) => {
  const s = await startServer();
  t.after(() => s.stop());
  const rec = await s.create("app_settings", { default_grinder: "C40", default_dose_g: 18 });
  assert.equal(rec.id, "brewlistsetting");
  await assert.rejects(s.create("app_settings", { default_grinder: "X" }), { status: 400 });
  const data = await s.api("GET", "/api/brewlist/export");
  await s.update("app_settings", rec.id, { default_grinder: "Anders" });
  await s.api("POST", "/api/brewlist/import", data);
  assert.equal((await s.get("app_settings", rec.id)).default_grinder, "C40");
});
