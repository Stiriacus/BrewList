const test = require("node:test");
const assert = require("node:assert/strict");
const { startServer } = require("./server.js");

const PASSWORD = "kaffee-ist-toll";
const KEY = "test-key-0123456789abcdef";
const LOGIN = "/api/collections/app_users/auth-with-password";

test("ohne Passwort bleibt alles offen", async (t) => {
  const s = await startServer({ env: { BREWLIST_PASSWORD: "", BREWLIST_API_KEY: "" } });
  t.after(() => s.stop());
  assert.deepEqual(await s.api("GET", "/api/brewlist/info"), { app: "BrewList", login_required: false, password_login: false, authenticated: true });
  assert.equal((await s.create("coffees", { name: "A" })).name, "A");
});

test("mit Passwort und API-Schlüssel", async (t) => {
  let s = await startServer({ env: { BREWLIST_PASSWORD: PASSWORD, BREWLIST_API_KEY: KEY } });
  t.after(() => s.stop());

  await t.test("anonym: nichts lesen, schreiben, exportieren oder registrieren", async () => {
    assert.equal((await s.api("GET", "/api/brewlist/info")).login_required, true);
    assert.equal((await s.list("recipes")).length, 0);
    await assert.rejects(s.create("coffees", { name: "A" }), { status: 400 });
    await assert.rejects(s.api("GET", "/api/brewlist/export"), { status: 401 });
    await assert.rejects(s.api("POST", "/api/brewlist/import", {}), { status: 401 });
    await assert.rejects(s.create("app_users", { username: "x", password: "12345678", passwordConfirm: "12345678" }));
  });

  await t.test("fremdes Konto aus der users-Collection hilft nicht", async () => {
    await s.create("users", { email: "x@example.com", password: "12345678", passwordConfirm: "12345678" });
    const { token } = await s.api("POST", "/api/collections/users/auth-with-password", { identity: "x@example.com", password: "12345678" });
    const headers = { authorization: token };
    assert.equal((await s.api("GET", "/api/collections/recipes/records", undefined, headers)).totalItems, 0);
    await assert.rejects(s.api("GET", "/api/brewlist/export", undefined, headers), { status: 401 });
  });

  await t.test("API-Schlüssel und Login öffnen alles", async () => {
    const { token } = await s.api("POST", LOGIN, { identity: "brewlist", password: PASSWORD });
    for (const authorization of [`Bearer ${KEY}`, token]) {
      const r = await s.api("GET", "/api/collections/recipes/records", undefined, { authorization });
      assert.ok(r.totalItems >= 6);
      assert.equal((await s.api("GET", "/api/brewlist/export", undefined, { authorization })).app, "BrewList");
    }
    await assert.rejects(s.api("GET", "/api/brewlist/export", undefined, { authorization: "Bearer falsch-0123456789abcdef" }), { status: 401 });
  });

  await t.test("Durchprobieren wird gebremst", async () => {
    const codes = [];
    for (let i = 0; i < 12; i++) {
      codes.push(await s.api("POST", LOGIN, { identity: "brewlist", password: "falsch" }).then(() => 200, (e) => e.status));
    }
    assert.equal(codes[0], 400);
    assert.equal(codes.at(-1), 429);
  });

  await t.test("Neustart: gleiche Sitzung gilt weiter, neues Passwort meldet ab, ohne Passwort offen", async () => {
    const restart = async (env) => {
      await s.stop({ keep: true });
      s = await startServer({ dir: s.dir, env });
    };
    await restart({ BREWLIST_PASSWORD: PASSWORD, BREWLIST_API_KEY: "" });
    const { token } = await s.api("POST", LOGIN, { identity: "brewlist", password: PASSWORD });
    const count = async () => (await s.api("GET", "/api/collections/recipes/records", undefined, { authorization: token })).totalItems;
    assert.ok(await count());
    await assert.rejects(s.api("GET", "/api/brewlist/export", undefined, { authorization: `Bearer ${KEY}` }), { status: 401 });
    await restart({ BREWLIST_PASSWORD: PASSWORD, BREWLIST_API_KEY: "" });
    assert.ok(await count());
    await restart({ BREWLIST_PASSWORD: "ganz-anderes-wort", BREWLIST_API_KEY: "" });
    assert.equal(await count(), 0);
    await restart({ BREWLIST_PASSWORD: "", BREWLIST_API_KEY: "" });
    assert.ok((await s.list("recipes")).length);
  });
});
