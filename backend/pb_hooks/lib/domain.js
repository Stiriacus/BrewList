// Auswertungen für API und MCP: Frische, fällige Wartung, Überblick, Statistik.
// Frische und Wartung rechnen wie die App (lib/core/inventory.dart, models/equipment.dart).

const { round1 } = require(`${__hooks}/lib/stock.js`);

const DAY = 24 * 60 * 60 * 1000;
const WARN_AFTER_DAYS = 90;
const LOW_STOCK_G = 40;

const date = (v) => (v ? new Date(String(v).replace(" ", "T")) : null);
const dayNumber = (d) => Math.floor(d.getTime() / DAY);
const daysBetween = (from, to) => dayNumber(to) - dayNumber(from);
const all = (app, name, sort) => app.findRecordsByFilter(name, "id != ''", sort || "created", 0, 0);

/** Trinkfenster in Tagen nach der Röstung: eigenes der Sorte oder nach Röstgrad. */
function peakWindow(coffee) {
  const [from, to] = { light: [10, 42], dark: [4, 28] }[coffee.getString("roast_level")] || [7, 35];
  const f = coffee.getFloat("peak_from_days") || from;
  return [f, Math.max(f, coffee.getFloat("peak_to_days") || to)];
}

/** Frische einer Packung. Eingefrorene Zeit zählt nicht als Alterung. */
function freshness(coffee, bag, now) {
  const [from, to] = peakWindow(coffee);
  const roast = date(bag.getString("roast_date"));
  const frozenAt = date(bag.getString("frozen_at"));
  let age = null;
  if (roast) {
    const total = daysBetween(roast, now);
    const frozen = bag.getFloat("frozen_days") + (frozenAt ? Math.max(0, daysBetween(frozenAt, now)) : 0);
    age = total < 0 ? total : Math.max(0, total - Math.round(frozen));
  }
  let stage;
  if (frozenAt) stage = "frozen";
  else if (age === null) stage = "unknown";
  else if (age < from) stage = "resting";
  else if (age <= to) stage = "peak";
  else stage = age > WARN_AFTER_DAYS ? "old" : "fading";
  return { stage, age_days: age, peak_from_days: from, peak_to_days: to };
}

const isLow = (remaining, size) => remaining < (size > 0 ? Math.min(LOW_STOCK_G, size * 0.2) : LOW_STOCK_G);

/** Stand aller Wartungsaufgaben; was zuerst erreicht ist (Tage oder Brühungen), zählt. */
function maintenance(app, now) {
  const tasks = all(app, "maintenance");
  if (!tasks.length) return [];
  const equipment = Object.fromEntries(all(app, "equipment").map((e) => [e.id, e]));
  const needsBrews = tasks.some((t) => t.getFloat("interval_brews") > 0);
  const brews = needsBrews ? all(app, "brews").map((b) => ({
    at: date(b.getString("brewed_at")), ids: b.getStringSlice("equipment_ids"),
    grinder: b.getString("grinder").trim().toLowerCase(),
  })) : [];
  return tasks.filter((t) => equipment[t.getString("equipment_id")]).map((t) => {
    const e = equipment[t.getString("equipment_id")];
    const name = e.getString("name").trim().toLowerCase();
    const last = date(t.getString("last_done_at"));
    const days = t.getFloat("interval_days");
    const count = t.getFloat("interval_brews");
    const used = (b) => b.ids.includes(e.id) || (e.getString("type") === "grinder" && b.grinder === name);
    const out = { id: t.id, title: t.getString("title"), equipment: e.getString("name"), last_done_at: t.getString("last_done_at") };
    if (days > 0) out.days_left = last ? days - daysBetween(last, now) : 0;
    if (count > 0) out.brews_left = count - brews.filter((b) => (!last || b.at > last) && used(b)).length;
    out.due = (out.days_left ?? 1) <= 0 || (out.brews_left ?? 1) <= 0;
    return out;
  });
}

/** Alles, was man für „Was soll ich heute brühen?“ braucht. */
function overview(app, now = new Date()) {
  const coffees = Object.fromEntries(all(app, "coffees").map((c) => [c.id, c]));
  const nameOf = (id) => (coffees[id] ? coffees[id].getString("name") : "");
  const recipes = Object.fromEntries(all(app, "recipes").map((r) => [r.id, r.getString("name")]));
  const bags = app.findRecordsByFilter("bags", "status != 'empty'", "status,roast_date", 0, 0)
    .filter((b) => coffees[b.getString("coffee_id")])
    .map((b) => {
      const c = coffees[b.getString("coffee_id")];
      return {
        bag_id: b.id, coffee_id: c.id, coffee: c.getString("name"), roaster: c.getString("roaster_name"),
        roast_level: c.getString("roast_level"), status: b.getString("status"),
        remaining_g: b.getFloat("remaining_g"), size_g: b.getFloat("size_g"),
        low: isLow(b.getFloat("remaining_g"), b.getFloat("size_g")), roast_date: b.getString("roast_date").slice(0, 10),
        freshness: freshness(c, b, now),
      };
    });
  return {
    now: now.toISOString(),
    total_stock_g: round1(bags.reduce((s, b) => s + b.remaining_g, 0)),
    bags,
    recent_brews: app.findRecordsByFilter("brews", "id != ''", "-brewed_at", 5, 0).map((b) => ({
      id: b.id, brewed_at: b.getString("brewed_at"), coffee: nameOf(b.getString("coffee_id")), method: b.getString("method"),
      recipe: recipes[b.getString("recipe_id")] || "", dose_g: b.getFloat("dose_g"), water_g: b.getFloat("water_g"),
      grind_setting: b.getString("grind_setting"), rating: b.getFloat("rating"), notes: b.getString("notes"),
    })),
    shopping_list: app.findRecordsByFilter("shopping_list", "is_checked = false", "created", 0, 0).map((s) => ({
      id: s.id, coffee: s.getString("coffee_name"), roaster: s.getString("roaster_name"), target_size_g: s.getFloat("target_size_g"),
    })),
    maintenance: maintenance(app, now),
  };
}

function parseDay(v, name) {
  if (!v) return "";
  const d = new Date(v);
  if (isNaN(d.getTime())) throw new BadRequestError(`${name} must be a date like 2026-01-31.`);
  return d.toISOString().replace("T", " ");
}

/** Statistik über Brühungen und Einkäufe; `from` einschließlich, `to` ausschließlich. */
function statistics(app, from, to) {
  const range = (field) => {
    const parts = [`${field} != ''`];
    const params = {};
    if (from) {
      parts.push(`${field} >= {:from}`);
      params.from = parseDay(from, "from");
    }
    if (to) {
      parts.push(`${field} < {:to}`);
      params.to = parseDay(to, "to");
    }
    return [parts.join(" && "), params];
  };
  const find = (name, field) => {
    const [filter, params] = range(field);
    return app.findRecordsByFilter(name, filter, field, 0, 0, params);
  };
  const brews = find("brews", "brewed_at");
  const names = Object.fromEntries(all(app, "coffees").map((c) => [c.id, c.getString("name")]));
  const avg = (list) => {
    const rated = list.map((b) => b.getFloat("rating")).filter((r) => r > 0);
    return rated.length ? round1(rated.reduce((s, r) => s + r, 0) / rated.length) : null;
  };
  const group = (key) => {
    const groups = {};
    for (const b of brews) (groups[key(b)] = groups[key(b)] || []).push(b);
    return Object.entries(groups)
      .map(([name, list]) => ({ name, brews: list.length, coffee_g: round1(list.reduce((s, b) => s + b.getFloat("dose_g"), 0)), average_rating: avg(list) }))
      .sort((a, b) => b.brews - a.brews);
  };
  const bought = find("bags", "purchase_date");
  return {
    brews: brews.length,
    coffee_used_g: round1(brews.reduce((s, b) => s + b.getFloat("dose_g"), 0)),
    average_rating: avg(brews),
    by_method: group((b) => b.getString("method") || "other"),
    by_coffee: group((b) => names[b.getString("coffee_id")] || "?"),
    purchases: {
      bags: bought.length,
      coffee_g: round1(bought.reduce((s, b) => s + b.getFloat("size_g"), 0)),
      spent_eur: Math.round(bought.reduce((s, b) => s + b.getFloat("price_eur"), 0) * 100) / 100,
    },
  };
}

module.exports = { freshness, maintenance, overview, statistics, isLow };
