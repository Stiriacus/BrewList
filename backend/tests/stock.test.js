// Reine Logik, ohne PocketBase: `node --test backend/tests/`
const test = require("node:test");
const assert = require("node:assert/strict");
const { move, choose } = require("../pb_hooks/lib/stock.js");

const bag = (remaining, status = "active") => ({ remaining, status });

test("Entnahme zieht die Dosis ab", () => {
  assert.deepEqual(move(bag(250), 0, 18.5), { remaining: 231.5, status: "active", taken: 18.5 });
});
test("Bearbeiten bucht nur die Differenz", () => {
  assert.equal(move(bag(200), 15, 18).remaining, 197);
});
test("Zu große Dosis zieht nur den Rest ab, Löschen bringt genau den zurück", () => {
  const r = move(bag(10), 0, 15);
  assert.deepEqual([r.remaining, r.taken], [0, 10]);
  assert.equal(move(bag(0), r.taken, 0).remaining, 10);
});
test("Brühen öffnet eine Vorratspackung", () => {
  assert.equal(move(bag(250, "stock"), 0, 15).status, "active");
});
test("Rückbuchung macht eine leere Packung wieder aktiv", () => {
  assert.deepEqual(move(bag(0, "empty"), 15, 0), { remaining: 15, status: "active", taken: 0 });
});
test("keine Rundungsfehler", () => {
  assert.equal(move(bag(0.3), 0, 0.1).remaining, 0.2);
});
test("Packungswahl: offen vor Vorrat vor offen-aber-leer", () => {
  const a0 = { id: "a0", ...bag(0) }, s = { id: "s", ...bag(250, "stock") }, a = { id: "a", ...bag(50) };
  assert.equal(choose([s, a0, a]).id, "a");
  assert.equal(choose([a0, s]).id, "s");
  assert.equal(choose([a0]).id, "a0");
  assert.equal(choose([]), null);
});
