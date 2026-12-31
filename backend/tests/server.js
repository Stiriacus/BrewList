// Startet PocketBase mit leerer Datenbank für die API-Tests.
// Programm über PB_BIN angeben (Standard: `pocketbase` im PATH).
const { spawn } = require("node:child_process");
const fs = require("node:fs");
const os = require("node:os");
const path = require("node:path");

async function startServer({ env = {}, port = 8190 + Math.floor(Math.random() * 500), dir } = {}) {
  const data = dir ?? fs.mkdtempSync(path.join(os.tmpdir(), "brewlist-test-"));
  const root = path.join(__dirname, "..");
  const proc = spawn(
    process.env.PB_BIN || "pocketbase",
    ["serve", `--http=127.0.0.1:${port}`, `--dir=${data}`, `--migrationsDir=${root}/pb_migrations`,
      `--hooksDir=${root}/pb_hooks`, "--automigrate=false", "--hooksWatch=false"],
    { env: { ...process.env, ...env } },
  );
  let log = "";
  proc.stdout.on("data", (d) => (log += d));
  proc.stderr.on("data", (d) => (log += d));
  const base = `http://127.0.0.1:${port}`;
  const headers = {};

  /** JSON-Anfrage; wirft bei Fehlerstatus mit Statuscode und Antwort. */
  async function api(method, url, body, extra = {}) {
    const res = await fetch(base + url, {
      method,
      headers: { ...(body === undefined ? {} : { "content-type": "application/json" }), ...headers, ...extra },
      body: body === undefined ? undefined : JSON.stringify(body),
    });
    const text = await res.text();
    let json = null;
    try {
      json = text ? JSON.parse(text) : null;
    } catch (_) {
      json = text;
    }
    if (!res.ok) throw Object.assign(new Error(`${method} ${url}: ${res.status} ${text}`), { status: res.status, json });
    return json;
  }
  const col = (name) => `/api/collections/${name}/records`;
  const server = {
    base, dir: data, headers, api, log: () => log,
    create: (name, body) => api("POST", col(name), body),
    get: (name, id) => api("GET", `${col(name)}/${id}`),
    list: async (name, query = "") => (await api("GET", `${col(name)}?perPage=500${query}`)).items,
    update: (name, id, body) => api("PATCH", `${col(name)}/${id}`, body),
    remove: (name, id) => api("DELETE", `${col(name)}/${id}`),
    async stop({ keep = false } = {}) {
      proc.kill();
      await new Promise((r) => (proc.exitCode !== null || proc.signalCode ? r() : proc.on("exit", r)));
      if (!keep) fs.rmSync(data, { recursive: true, force: true });
    },
  };
  for (let i = 0; i < 100; i++) {
    try {
      await api("GET", "/api/health");
      return server;
    } catch (_) {
      if (proc.exitCode !== null) break;
      await new Promise((r) => setTimeout(r, 100));
    }
  }
  await server.stop();
  throw new Error(`PocketBase startet nicht:\n${log}`);
}

module.exports = { startServer };
