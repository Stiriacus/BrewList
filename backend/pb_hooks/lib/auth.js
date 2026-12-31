// Optionaler Zugriffsschutz, gesteuert über Umgebungsvariablen:
//   BREWLIST_PASSWORD  Passwort für die App. Leer = offen wie bisher.
//   BREWLIST_API_KEY   Schlüssel für Skripte und MCP (Authorization: Bearer …).

const USERNAME = "brewlist";
const RULE = '@request.auth.collectionName = "app_users"';

const password = () => $os.getenv("BREWLIST_PASSWORD");
const apiKey = () => $os.getenv("BREWLIST_API_KEY");
const isProtected = () => password() !== "" || apiKey() !== "";

function findUser(app) {
  try {
    return app.findFirstRecordByData("app_users", "username", USERNAME);
  } catch (_) {
    return null;
  }
}

/** Alle Daten-Collections der App (ohne Systemtabellen und Konten). */
function dataCollections(app) {
  return app.findAllCollections("base").filter((c) => !c.system);
}

const RULES = ["listRule", "viewRule", "createRule", "updateRule", "deleteRule"];

/** Regeln als einfache Werte: Direkt gelesen sind es Go-Zeiger, `=== ""` träfe nie zu. */
function rulesOf(collection) {
  const plain = JSON.parse(JSON.stringify(collection));
  return Object.fromEntries(RULES.map((r) => [r, plain[r] === undefined ? null : plain[r]]));
}

/** Bringt Konto und Zugriffsregeln beim Start auf den Stand der Umgebung. */
function setup(app) {
  if (password() !== "" && password().length < 8) {
    throw new Error("BREWLIST_PASSWORD must have at least 8 characters.");
  }
  if (apiKey() !== "" && apiKey().length < 20) {
    throw new Error("BREWLIST_API_KEY must have at least 20 characters.");
  }
  app.runInTransaction((tx) => {
    let user = findUser(tx);
    if (isProtected()) {
      if (!user) {
        user = new Record(tx.findCollectionByNameOrId("app_users"));
        user.set("username", USERNAME);
        user.setEmail("brewlist@localhost.invalid");
        user.setPassword($security.randomString(40));
      }
      if (password() === "") {
        // Nur API-Schlüssel gesetzt: Anmeldung per Passwort ausschließen.
        user.setPassword($security.randomString(40));
        tx.save(user);
      } else if (!user.validatePassword(password())) {
        // Neues Passwort meldet alle Geräte ab; unverändert bleiben sie angemeldet.
        user.setPassword(password());
        tx.save(user);
      }
    } else if (user) {
      tx.delete(user);
    }

    const rule = isProtected() ? RULE : "";
    for (const c of dataCollections(tx)) {
      // Nur eigene Regeln anfassen, nicht vom Betreiber angepasste.
      const current = rulesOf(c);
      let changed = false;
      for (const r of RULES) {
        if (current[r] === rule || (current[r] !== "" && current[r] !== RULE)) continue;
        c[r] = rule;
        changed = true;
      }
      if (changed) tx.save(c);
    }
    if (isProtected()) {
      for (const c of dataCollections(tx)) {
        const now = rulesOf(c);
        if (RULES.some((r) => now[r] === "")) throw new Error(`Collection ${c.name} is still public.`);
      }
    }

    // Anmeldeversuche begrenzen (Schutz vor Durchprobieren).
    const settings = tx.settings();
    if (isProtected() && !settings.rateLimits.enabled) {
      settings.rateLimits.enabled = true;
      settings.rateLimits.rules = [{ label: "*:authWithPassword", maxRequests: 10, duration: 60, audience: "" }];
      tx.save(settings);
    }
  });
}

/** Meldet Anfragen mit gültigem API-Schlüssel als App-Konto an. */
function applyApiKey(e) {
  if (apiKey() === "" || e.auth) return;
  const header = e.request.header.get("Authorization") || "";
  const token = header.replace(/^Bearer\s+/i, "");
  if (token && $security.equal(token, apiKey())) e.auth = findUser(e.app);
}

function isAllowed(e) {
  if (!isProtected()) return true;
  return !!e.auth && (e.auth.collection().name === "app_users" || e.hasSuperuserAuth());
}

/** Für eigene Endpunkte: gleiche Regel wie bei den Collections. */
function requireAccess(e) {
  if (!isAllowed(e)) throw new UnauthorizedError("Login or API key required.");
}

module.exports = { USERNAME, setup, applyApiKey, isAllowed, requireAccess, isProtected, password };
