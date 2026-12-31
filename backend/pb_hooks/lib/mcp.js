// MCP-Server (Model Context Protocol) über „Streamable HTTP“ ohne Sitzungen:
// Jede Anfrage ist eine JSON-RPC-Nachricht und bekommt eine JSON-Antwort.
// Die Werkzeuge speichern über dieselben Hooks wie App und REST-API.

const { COLLECTIONS, plain } = require(`${__hooks}/lib/backup.js`);
const domain = require(`${__hooks}/lib/domain.js`);
const recipes = require(`${__hooks}/lib/recipes.js`);

const VERSIONS = ["2025-11-25", "2025-06-18", "2025-03-26", "2024-11-05"];
const METHODS = ["v60", "espresso", "aeropress", "chemex", "french_press", "vollautomat", "other"];
const READ_ONLY = ["stock_deducted_g", "ratio", "extraction_pct"];
const SETTINGS_ID = "brewlistsetting";

const INSTRUCTIONS = `BrewList tracks coffee beans, bags, brews, recipes and equipment.
A coffee is the variety; its bags hold stock, roast date and price. Start with get_overview to see what is on the shelf, how fresh it is and which maintenance is due.
Prefer the specific tools (log_brew, add_coffee, add_bag, adjust_stock, set_bag_state, complete_maintenance); use the *_record tools for everything else and describe_collections to learn the fields.
Logging a brew deducts its dose from the bag automatically, and deleting it puts the dose back. Never correct stock by hand for a brew.
Amounts are grams, temperatures °C, durations seconds, prices EUR, ratings 1-5 (0 = not rated).`;

/** Fehler, den das Modell sehen und selbst beheben soll. */
class ToolError extends Error {}

// ------------------------------------------------------------------- Helfer

const list = (app, name) => app.findRecordsByFilter(name, "id != ''", "created", 0, 0);

/** Datensatz ohne leere Texte, damit Antworten kurz bleiben. */
function compact(rec) {
  return Object.fromEntries(Object.entries(plain(rec)).filter(([, v]) => v !== "" && v !== null && !(Array.isArray(v) && !v.length)));
}

function findById(app, collection, id) {
  try {
    return app.findRecordById(collection, id);
  } catch (_) {
    return null;
  }
}

function mustFind(app, collection, id) {
  const rec = findById(app, collection, id);
  if (!rec) throw new ToolError(`No record with id "${id}" in ${collection}.`);
  return rec;
}

/** Sucht nach ID oder Name; mehrdeutige Namen werden zurückgefragt. */
function resolve(app, collection, ref, field) {
  const byId = /^[a-z0-9]{15}$/.test(ref) ? findById(app, collection, ref) : null;
  if (byId) return byId;
  const wanted = ref.trim().toLowerCase();
  if (!wanted) throw new ToolError(`Empty name for ${collection}.`);
  const nameOf = (r) => r.getString(field || "name").toLowerCase();
  const every = list(app, collection);
  let hits = every.filter((r) => nameOf(r) === wanted);
  if (!hits.length) hits = every.filter((r) => nameOf(r).includes(wanted));
  if (hits.length === 1) return hits[0];
  const show = (hits.length ? hits : every).slice(0, 25).map((r) => `${r.getString(field || "name")} (${r.id})`).join(", ");
  throw new ToolError(hits.length ? `"${ref}" is ambiguous in ${collection}, use an id: ${show}` : `Nothing named "${ref}" in ${collection}. Available: ${show || "none"}`);
}

function fieldsOf(app, collection) {
  return JSON.parse(JSON.stringify(app.findCollectionByNameOrId(collection))).fields;
}

const writable = (f) => f.name !== "id" && f.type !== "autodate" && f.type !== "file" && !READ_ONLY.includes(f.name);

function assign(app, rec, collection, data) {
  const allowed = fieldsOf(app, collection).filter(writable).map((f) => f.name);
  const wrong = Object.keys(data).filter((k) => !allowed.includes(k));
  if (wrong.length) throw new ToolError(`Unknown or read-only fields: ${wrong.join(", ")}. Writable in ${collection}: ${allowed.join(", ")}`);
  for (const [k, v] of Object.entries(data)) rec.set(k, v);
  return rec;
}

function insert(app, collection, data) {
  const rec = assign(app, new Record(app.findCollectionByNameOrId(collection)), collection, data);
  app.save(rec);
  return rec;
}

const defined = (o) => Object.fromEntries(Object.entries(o).filter(([, v]) => v !== undefined));

/** Packung nach ID oder die nächste zum Brühen der genannten Sorte. */
function bagFor(app, args) {
  if (args.bag_id) return mustFind(app, "bags", args.bag_id);
  if (!args.coffee) throw new ToolError("Give either bag_id or coffee.");
  const coffee = resolve(app, "coffees", args.coffee);
  const id = require(`${__hooks}/lib/stock.js`).pickBagId(app, coffee.id);
  if (!id) throw new ToolError(`"${coffee.getString("name")}" has no bag that is not empty.`);
  return mustFind(app, "bags", id);
}

/** `@collection`/`@request` könnten in fremde Tabellen wie die Konten greifen. */
function safeExpression(s) {
  if (/@(collection|request)/i.test(s)) throw new ToolError("@collection and @request are not allowed here.");
  return s;
}

// --------------------------------------------------------------- Werkzeuge

const text = (description) => ({ type: "string", description });
const number = (description, more) => ({ type: "number", minimum: 0, description, ...more });
const oneOf = (values, description) => ({ type: "string", enum: values, description });
const collectionArg = oneOf(COLLECTIONS, "Collection name");
const COFFEE = text("Coffee name or id");

const COFFEE_FIELDS = {
  name: text("Name of the coffee"),
  roaster_name: text("Roaster; linked automatically if it is already known"),
  origin_country: text("Country of origin"), origin_region: text("Region"), altitude: text("e.g. 1800 m"),
  process: oneOf(["washed", "natural", "honey", "anaerobic", "other"], "Processing"),
  roast_level: oneOf(["light", "medium", "dark", "omni"], "Roast level"),
  tasting_notes: { type: "array", items: { type: "string" }, description: "e.g. [\"jasmine\", \"peach\"]" },
};
const BAG_FIELDS = {
  size_g: number("Bag size in g"), roast_date: text("YYYY-MM-DD"), purchase_date: text("YYYY-MM-DD, default today"),
  price_eur: number("Price of the bag"), remaining_g: number("Default: full bag"),
  status: oneOf(["stock", "active"], "stock = sealed (default), active = open"), notes: text("Notes"),
};
const pick = (o, spec) => defined(Object.fromEntries(Object.keys(spec).map((k) => [k, o[k]])));

function newBag(app, coffeeId, bag) {
  if (!(bag.size_g > 0)) throw new ToolError("A bag needs size_g.");
  return insert(app, "bags", { purchase_date: new Date().toISOString().slice(0, 10), ...pick(bag, BAG_FIELDS), coffee_id: coffeeId });
}

const TOOLS = [
  {
    name: "get_overview", kind: "read",
    description: "Current state: bags with stock and freshness (resting, peak, fading, old, frozen), recent brews, shopping list, maintenance and settings.",
    run: (app) => {
      const settings = findById(app, "app_settings", SETTINGS_ID);
      return { ...domain.overview(app), settings: settings ? compact(settings) : {} };
    },
  },
  {
    name: "get_statistics", kind: "read", description: "Brews, coffee used, ratings by method and coffee, and purchases in a period.",
    props: { from: text("First day, YYYY-MM-DD"), to: text("Day after the last one, YYYY-MM-DD") },
    run: (app, a) => domain.statistics(app, a.from, a.to),
  },
  {
    name: "log_brew", kind: "write",
    description: "Log a brew and deduct its dose from the bag. Values left out come from the recipe, else from the default settings.",
    props: {
      coffee: COFFEE, recipe: text("Recipe name or id"), method: oneOf(METHODS, "Brew method"),
      dose_g: number("Ground coffee in g"), water_g: number("Water in g; for espresso the yield"),
      water_temp_c: number("Water temperature", { maximum: 100 }), brew_time_sec: number("Total time in seconds"),
      grinder: text("Grinder"), grind_setting: text("Grind setting"),
      equipment: { type: "array", items: { type: "string" }, description: "Names or ids of equipment used" },
      bag_id: text("Bag; default is the open one with the oldest roast"),
      brewed_at: text("ISO time, default now"), rating: number("1-5", { maximum: 5 }),
      ...Object.fromEntries(["acidity", "sweetness", "body", "bitterness", "aroma"].map((k) => [k, number(`${k}, 0-5`, { maximum: 5 })])),
      tds_pct: number("Measured TDS in %; extraction is calculated"), beverage_g: number("Measured beverage weight"),
      water_recipe: text("Water used"), water_hardness_dh: number("Water hardness in °dH"),
      pressure_bar: number("Espresso pressure"), preinfusion_sec: number("Preinfusion in seconds"), notes: text("Notes"),
    },
    required: ["coffee"],
    run: (app, a) => {
      const coffee = resolve(app, "coffees", a.coffee);
      const recipe = a.recipe ? resolve(app, "recipes", a.recipe) : null;
      const settings = findById(app, "app_settings", SETTINGS_ID);
      const setting = (k) => (settings && settings.getFloat(k)) || 0;
      const method = a.method || (recipe && recipe.getString("method")) || (settings && settings.getString("default_method")) || "v60";
      const espresso = method === "espresso";
      const dose = a.dose_g ?? ((recipe && recipe.getFloat("default_dose_g")) || (espresso ? 18 : setting("default_dose_g") || 15));
      const ratio = (recipe && recipe.getFloat("default_ratio")) || (espresso ? 2 : setting("default_ratio") || 16);
      const { coffee: _c, recipe: _r, equipment, ...rest } = a;
      const total = (key) => (recipe ? recipes.fromRecord(recipe).phases : []).reduce((s, p) => s + (p[key] || 0), 0);
      if (rest.brew_time_sec === undefined) rest.brew_time_sec = total("duration_sec");
      // Die Aufgüsse sind genauer als das gerundete Verhältnis (15 g × 16,67).
      const scale = recipe && recipe.getFloat("default_dose_g") > 0 ? dose / recipe.getFloat("default_dose_g") : 0;
      const water = a.water_g ?? Math.round((total("water_add_g") * scale || dose * ratio) * 10) / 10;
      const rec = insert(app, "brews", {
        brewed_at: new Date().toISOString(), grinder: settings ? settings.getString("default_grinder") : "",
        water_temp_c: (recipe && recipe.getFloat("water_temp_c")) || (espresso ? 93 : setting("default_temp_c") || 93),
        ...rest, method, dose_g: dose, water_g: water,
        coffee_id: coffee.id, recipe_id: recipe ? recipe.id : "",
        equipment_ids: (equipment || []).map((e) => resolve(app, "equipment", e).id),
      });
      const bag = findById(app, "bags", rec.getString("bag_id"));
      const out = { brew: compact(rec), coffee: coffee.getString("name"), bag: bag ? compact(bag) : null };
      if (rec.getFloat("stock_deducted_g") < dose) out.warning = `Only ${rec.getFloat("stock_deducted_g")} g could be deducted from stock.`;
      return out;
    },
  },
  {
    name: "add_coffee", kind: "write", description: "Add a new coffee, optionally with its first bag.",
    props: { ...COFFEE_FIELDS, bag: { type: "object", properties: BAG_FIELDS, required: ["size_g"], additionalProperties: false, description: "First bag" } },
    required: ["name"],
    run: (app, a) => {
      const roaster = a.roaster_name && list(app, "roasters").find((r) => r.getString("name").toLowerCase() === a.roaster_name.trim().toLowerCase());
      const coffee = insert(app, "coffees", { ...pick(a, COFFEE_FIELDS), roaster_id: roaster ? roaster.id : "" });
      return { coffee: compact(coffee), bag: a.bag ? compact(newBag(app, coffee.id, a.bag)) : null };
    },
  },
  {
    name: "add_bag", kind: "write", description: "Add another bag of a coffee that already exists.",
    props: { coffee: COFFEE, ...BAG_FIELDS }, required: ["coffee", "size_g"],
    run: (app, a) => ({ bag: compact(newBag(app, resolve(app, "coffees", a.coffee).id, a)) }),
  },
  {
    name: "adjust_stock", kind: "write",
    description: "Change the stock of a bag without a brew. A positive amount removes coffee, a negative one adds it.",
    props: {
      bag_id: text("Bag id"), coffee: text("Coffee name or id instead of bag_id; takes the bag that is brewed next"),
      amount_g: { type: "number", description: "Grams to remove (negative adds)" },
      reason: oneOf(["spilled", "gifted", "dial_in", "correction", "other"], "Reason"), note: text("Note"),
    },
    required: ["amount_g", "reason"],
    run: (app, a) => {
      if (!a.amount_g) throw new ToolError("amount_g must not be 0.");
      const bag = bagFor(app, a);
      const rec = insert(app, "stock_adjustments", defined({ bag_id: bag.id, amount_g: a.amount_g, reason: a.reason, note: a.note }));
      return { adjustment: compact(rec), bag: compact(mustFind(app, "bags", bag.id)) };
    },
  },
  {
    name: "set_bag_state", kind: "write", description: "Open, freeze, thaw or finish a bag. Frozen time does not count as ageing.",
    props: { bag_id: text("Bag id"), coffee: text("Coffee name or id instead of bag_id"), action: oneOf(["open", "freeze", "thaw", "empty"], "What happens to the bag") },
    required: ["action"],
    run: (app, a) => {
      const bag = bagFor(app, a);
      if (a.action === "open") bag.set("status", "active");
      if (a.action === "empty") bag.set("status", "empty");
      if (a.action === "thaw") bag.set("frozen_at", "");
      if (a.action === "freeze" && !bag.getString("frozen_at")) bag.set("frozen_at", new Date().toISOString());
      app.save(bag);
      return { bag: compact(bag) };
    },
  },
  {
    name: "complete_maintenance", kind: "write", description: "Mark a maintenance task as done; its interval starts again.",
    props: { task: text("Task title or id"), done_at: text("ISO time, default now") }, required: ["task"],
    run: (app, a) => {
      const rec = resolve(app, "maintenance", a.task, "title");
      rec.set("last_done_at", a.done_at || new Date().toISOString());
      app.save(rec);
      return { task: domain.maintenance(app, new Date()).find((t) => t.id === rec.id) || compact(rec) };
    },
  },
  {
    name: "update_settings", kind: "write", description: "Change the settings shared by all devices. Only the given fields change.",
    props: {
      default_grinder: text("Default grinder"), default_method: oneOf(METHODS, "Default method"), default_dose_g: number("Default dose"),
      default_temp_c: number("Default temperature", { maximum: 100 }), default_ratio: number("16 means 1:16"),
      external_api_url: text("URL of the external catalogue"), tile_url: text("Map tiles; empty = default"),
    },
    run: (app, a) => {
      const rec = findById(app, "app_settings", SETTINGS_ID) || new Record(app.findCollectionByNameOrId("app_settings"));
      app.save(assign(app, rec, "app_settings", a));
      return { settings: compact(rec) };
    },
  },
  {
    name: "export_recipe", kind: "read", description: "Export a recipe for other apps.",
    props: {
      recipe: text("Recipe name or id"),
      format: oneOf(["schema", "tandoor", "brewlist", "html"], "schema = schema.org for Mealie, Tandoor, Nextcloud Cookbook (default)"),
      language: oneOf(["de", "en"], "Language of ingredient names"),
    },
    required: ["recipe"],
    run: (app, a) => recipes.exportAs(resolve(app, "recipes", a.recipe), a.format || "schema", a.language),
  },
  {
    name: "import_recipes", kind: "write", description: "Import recipes from BrewList, schema.org (JSON-LD or page HTML) or Tandoor. Missing values are guessed and listed as warnings.",
    props: { text: text("JSON or HTML"), dry_run: { type: "boolean", description: "Only show the result" } }, required: ["text"],
    run: (app, a) => ({ results: recipes.importAll(app, a.text, !!a.dry_run) }),
  },
  {
    name: "describe_collections", kind: "read", description: "Fields of the collections for the *_record tools.",
    props: { collection: collectionArg },
    run: (app, a) => Object.fromEntries((a.collection ? [a.collection] : COLLECTIONS).map((name) => [name, fieldsOf(app, name).map((f) => {
      const out = { name: f.name, type: f.type };
      if (f.required && f.name !== "id") out.required = true;
      if (f.values) out.values = f.values;
      if (!writable(f)) out.read_only = true;
      if (f.type === "relation") out.references = app.findCollectionByNameOrId(f.collectionId).name;
      return out;
    })])),
  },
  {
    name: "list_records", kind: "read",
    description: "List records. filter uses PocketBase syntax, e.g. rating >= 4 && coffee_id.name ~ \"Yirga\" or brewed_at >= \"2026-01-01\".",
    props: {
      collection: collectionArg, filter: text("Filter expression"), sort: text("e.g. -brewed_at,name"),
      limit: { type: "integer", minimum: 1, maximum: 200, description: "Default 30" }, offset: { type: "integer", minimum: 0, description: "Skip this many" },
    },
    required: ["collection"],
    run: (app, a) => {
      const limit = a.limit || 30;
      const rows = app.findRecordsByFilter(a.collection, safeExpression(a.filter || "") || "id != ''", safeExpression(a.sort || "-created"), limit + 1, a.offset || 0);
      return { records: rows.slice(0, limit).map(compact), has_more: rows.length > limit };
    },
  },
  {
    name: "get_record", kind: "read", description: "Read one record.", props: { collection: collectionArg, id: text("Record id") }, required: ["collection", "id"],
    run: (app, a) => compact(mustFind(app, a.collection, a.id)),
  },
  {
    name: "create_record", kind: "write", description: "Create a record, e.g. a roaster, recipe, equipment, maintenance task or shopping list entry.",
    props: { collection: collectionArg, data: { type: "object", description: "Fields, see describe_collections" } }, required: ["collection", "data"],
    run: (app, a) => compact(insert(app, a.collection, a.data)),
  },
  {
    name: "update_record", kind: "write", description: "Change fields of a record. Fields left out stay as they are.",
    props: { collection: collectionArg, id: text("Record id"), data: { type: "object", description: "Fields to change" } }, required: ["collection", "id", "data"],
    run: (app, a) => {
      const rec = assign(app, mustFind(app, a.collection, a.id), a.collection, a.data);
      app.save(rec);
      return compact(rec);
    },
  },
  {
    name: "delete_record", kind: "delete",
    description: "Delete a record for good. Deleting a coffee also deletes its bags and brews. Ask the user first.",
    props: { collection: collectionArg, id: text("Record id") }, required: ["collection", "id"],
    run: (app, a) => {
      app.delete(mustFind(app, a.collection, a.id));
      return { deleted: a.id };
    },
  },
];

const schemaOf = (t) => ({ type: "object", properties: t.props || {}, required: t.required || [], additionalProperties: false });

const definition = (t) => ({
  name: t.name, description: t.description, inputSchema: schemaOf(t),
  annotations: { readOnlyHint: t.kind === "read", destructiveHint: t.kind === "delete", openWorldHint: false },
});

/** Prüft die Argumente gegen den Teil von JSON Schema, den die Werkzeuge nutzen. */
function check(value, schema, path) {
  const fail = (msg) => {
    throw new ToolError(`${path || "arguments"}: ${msg}`);
  };
  const type = Array.isArray(value) ? "array" : value === null ? "null" : typeof value;
  if (schema.type === "integer" ? !Number.isInteger(value) : type !== schema.type) fail(`must be of type ${schema.type}`);
  if (schema.enum && !schema.enum.includes(value)) fail(`must be one of ${schema.enum.join(", ")}`);
  if (schema.minimum !== undefined && value < schema.minimum) fail(`must be at least ${schema.minimum}`);
  if (schema.maximum !== undefined && value > schema.maximum) fail(`must be at most ${schema.maximum}`);
  if (schema.items) value.forEach((v, i) => check(v, schema.items, `${path}[${i}]`));
  if (schema.properties) {
    for (const k of schema.required || []) if (value[k] === undefined) fail(`"${k}" is required`);
    for (const [k, v] of Object.entries(value)) {
      if (!Object.prototype.hasOwnProperty.call(schema.properties, k)) fail(`unknown argument "${k}"`);
      check(v, schema.properties[k], path ? `${path}.${k}` : k);
    }
  }
}

function callTool(app, params) {
  const tool = TOOLS.find((t) => t.name === params.name);
  if (!tool) return null;
  const result = (value, isError) => ({
    content: [{ type: "text", text: typeof value === "string" ? value : JSON.stringify(value) }], ...(isError ? { isError: true } : {}),
  });
  try {
    const args = params.arguments || {};
    check(args, schemaOf(tool), "");
    let out;
    if (tool.kind === "read") out = tool.run(app, args);
    else app.runInTransaction((tx) => { out = tool.run(tx, args); });
    return result(out);
  } catch (err) {
    return result(String((err && err.message) || err).replace(/^GoError:\s*/, ""), true);
  }
}

// ---------------------------------------------------------------- Protokoll

/** Beantwortet eine JSON-RPC-Nachricht; `null`, wenn keine Antwort erwartet wird. */
function handle(app, msg) {
  const error = (code, message) => ({ jsonrpc: "2.0", id: (msg && msg.id) ?? null, error: { code, message } });
  if (!msg || typeof msg !== "object" || Array.isArray(msg) || msg.jsonrpc !== "2.0") return error(-32600, "Invalid Request");
  if (typeof msg.method !== "string") return "result" in msg || "error" in msg ? null : error(-32600, "Invalid Request");
  if (msg.id === undefined) return null; // Benachrichtigung
  const ok = (result) => ({ jsonrpc: "2.0", id: msg.id, result });
  const params = msg.params || {};
  switch (msg.method) {
    case "initialize":
      return ok({
        protocolVersion: VERSIONS.includes(params.protocolVersion) ? params.protocolVersion : VERSIONS[0],
        capabilities: { tools: {} }, serverInfo: { name: "brewlist", title: "BrewList", version: require(`${__hooks}/lib/version.js`) }, instructions: INSTRUCTIONS,
      });
    case "ping": return ok({});
    case "tools/list": return ok({ tools: TOOLS.map(definition) });
    case "tools/call": {
      const result = callTool(app, params);
      return result ? ok(result) : error(-32602, `Unknown tool: ${params.name}`);
    }
    default: return error(-32601, `Method not found: ${msg.method}`);
  }
}

/** Ergebnis für den HTTP-Endpunkt: Status und JSON-Antwort (oder nichts). */
function respond(app, body) {
  let msg;
  try {
    msg = JSON.parse(body);
  } catch (_) {
    return { status: 400, json: { jsonrpc: "2.0", id: null, error: { code: -32700, message: "Parse error" } } };
  }
  // Sammelanfragen gibt es nur bis Protokollversion 2025-03-26.
  const batch = Array.isArray(msg) && msg.length > 0;
  const answers = (batch ? msg.slice(0, 50) : [msg]).map((m) => handle(app, m)).filter(Boolean);
  if (!answers.length) return { status: 202 };
  return { status: 200, json: batch ? answers : answers[0] };
}

module.exports = { respond, VERSIONS, TOOLS };
