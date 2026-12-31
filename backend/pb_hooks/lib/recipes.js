// Rezepte austauschen. Schreiben: BrewList, schema.org (Mealie, Tandoor,
// Nextcloud Cookbook …), Tandoor-Export und HTML. Lesen: alle vier, dazu
// Webseiten mit eingebettetem schema.org-Rezept.
//
// Brühphasen werden als lesbarer Text geschrieben, z. B.
//   „Blooming (0:00–0:45, +50 g → 50 g): Gleichmäßig benetzen“
// und genau so wieder gelesen. So überleben Zeiten und Wassermengen auch den
// Umweg über eine Rezeptverwaltung.

const METHODS = {
  aeropress: /aero\s*press/i,
  chemex: /chemex/i,
  french_press: /french\s*press|stempelkanne|cafeti[eè]re/i,
  v60: /\bv\s?60\b|hario|pour[\s-]?over|handfilter|filterkaffee/i,
  vollautomat: /vollautomat|bean[\s-]to[\s-]cup/i,
  espresso: /espresso|siebträger|portafilter/i,
};
const METHOD_LABELS = {
  v60: "V60", espresso: "Espresso", aeropress: "AeroPress", chemex: "Chemex", french_press: "French Press",
  vollautomat: "Vollautomat", other: "Coffee",
};
const TEXT = {
  de: { coffee: "Kaffee, gemahlen", water: "Wasser", temp: "Wassertemperatur", ratio: "Brühverhältnis" },
  en: { coffee: "coffee, ground", water: "water", temp: "Water temperature", ratio: "Brew ratio" },
};
const COFFEE = /kaffee|coffee|espresso|bohne|\bbeans?\b|caf[eé]/i;
const WATER = /wasser|\bwater\b|\beau\b|agua/i;

const round1 = (v) => Math.round(v * 10) / 10;
const clock = (sec) => `${Math.floor(sec / 60)}:${String(Math.round(sec % 60)).padStart(2, "0")}`;
const num = (s) => parseFloat(String(s).replace(",", "."));
const str = (v) => (v === null || v === undefined ? "" : String(v)).trim();
const list = (v) => (Array.isArray(v) ? v : v === null || v === undefined || v === "" ? [] : [v]);
const languageOf = (v) => (TEXT[v] ? v : "en");

// ---------------------------------------------------------------- Schreiben

/** Rezept als einfache Werte, unabhängig vom Datensatz. */
function fromRecord(rec) {
  const o = JSON.parse(JSON.stringify(rec));
  const phases = list(o.phases).slice().sort((a, b) => (a.step || 0) - (b.step || 0));
  return {
    name: o.name, author: o.author || "", method: o.method || "other", default_dose_g: o.default_dose_g,
    default_ratio: o.default_ratio, water_temp_c: o.water_temp_c, description: o.description || "", phases,
  };
}

function phaseTexts(phases) {
  let time = 0;
  let water = 0;
  return phases.map((p) => {
    const start = time;
    time += p.duration_sec || 0;
    water = round1(water + (p.water_add_g || 0));
    const pour = p.water_add_g > 0 ? `, +${round1(p.water_add_g)} g → ${water} g` : "";
    const head = `${str(p.title)} (${clock(start)}–${clock(time)}${pour})`.trim();
    return p.instruction ? `${head}: ${p.instruction}` : head;
  });
}

const totalSeconds = (r) => r.phases.reduce((s, p) => s + (p.duration_sec || 0), 0);
const waterOf = (r) => round1(r.phases.reduce((s, p) => s + (p.water_add_g || 0), 0) || r.default_dose_g * r.default_ratio);

function facts(r, t) {
  return [
    r.water_temp_c > 0 ? `${t.temp}: ${r.water_temp_c} °C` : "",
    r.default_ratio > 0 ? `${t.ratio}: 1:${round1(r.default_ratio)}` : "",
  ].filter(Boolean).join(", ");
}

const toBrewList = (recipes) => ({ app: "BrewList", type: "recipes", version: 1, recipes });

function toSchema(r, lang) {
  const t = TEXT[languageOf(lang)];
  const sec = totalSeconds(r);
  const texts = phaseTexts(r.phases);
  return {
    "@context": "https://schema.org",
    "@type": "Recipe",
    name: r.name,
    ...(r.author ? { author: { "@type": "Person", name: r.author } } : {}),
    description: [r.description, facts(r, t)].filter(Boolean).join("\n"),
    recipeCategory: METHOD_LABELS[r.method] || METHOD_LABELS.other,
    keywords: `BrewList, ${METHOD_LABELS[r.method] || METHOD_LABELS.other}`,
    recipeYield: "1",
    totalTime: `PT${Math.floor(sec / 60)}M${sec % 60}S`,
    recipeIngredient: [`${round1(r.default_dose_g)} g ${t.coffee}`, `${waterOf(r)} g ${t.water}`],
    recipeInstructions: r.phases.map((p, i) => ({ "@type": "HowToStep", name: str(p.title) || `${i + 1}`, text: texts[i] })),
    // Eigenes Feld für den verlustfreien Weg zurück; andere Apps übergehen es.
    brewlist: r,
  };
}

/** Inhalt der `recipe.json` eines Tandoor-Exports. */
function toTandoor(r, lang) {
  const t = TEXT[languageOf(lang)];
  const ingredient = (name, amount, order) => ({
    food: { name, plural_name: null, ignore_shopping: false, supermarket_category: null },
    unit: { name: "g", plural_name: null, description: null },
    amount, note: "", order, is_header: false, no_amount: false,
  });
  const texts = phaseTexts(r.phases);
  const phases = r.phases.length ? r.phases : [{ title: r.name }];
  return {
    name: r.name.slice(0, 128),
    description: [r.description, facts(r, t)].filter(Boolean).join("\n").slice(0, 512),
    keywords: ["BrewList", METHOD_LABELS[r.method] || METHOD_LABELS.other].map((name) => ({ name, description: "" })),
    steps: phases.map((p, i) => ({
      name: str(p.title).slice(0, 128),
      instruction: texts[i] || "",
      ingredients: i > 0 ? [] : [ingredient(t.coffee, round1(r.default_dose_g), 0), ingredient(t.water, waterOf(r), 1)],
      time: Math.ceil((p.duration_sec || 0) / 60),
      order: i,
      show_as_header: false,
      show_ingredients_table: true,
    })),
    working_time: Math.ceil(totalSeconds(r) / 60),
    waiting_time: 0,
    internal: true,
    nutrition: null,
    servings: 1,
    servings_text: "",
    source_url: "",
  };
}

const escapeHtml = (s) => str(s).replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;");

/** Eigenständige Seite: für Menschen lesbar, für Rezept-Apps per URL importierbar. */
function toHtml(r, lang) {
  const schema = toSchema(r, lang);
  const json = JSON.stringify(schema).replace(/</g, "\\u003c");
  const items = (tag, rows) => `<${tag}>${rows.map((x) => `<li>${escapeHtml(x)}</li>`).join("")}</${tag}>`;
  return `<!doctype html>
<html lang="${languageOf(lang)}"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>${escapeHtml(r.name)}</title>
<style>body{font:16px/1.5 system-ui,sans-serif;max-width:40rem;margin:2rem auto;padding:0 1rem;background:#f6efe5;color:#1c1b1a}li{margin:.4rem 0}</style>
<script type="application/ld+json">${json}</script></head>
<body><h1>${escapeHtml(r.name)}</h1><p>${escapeHtml(r.author)}</p><p>${escapeHtml(schema.description).replace(/\n/g, "<br>")}</p>
${items("ul", schema.recipeIngredient)}
${items("ol", schema.recipeInstructions.map((s) => s.text))}
</body></html>
`;
}

// -------------------------------------------------------------------- Lesen

const unescapeHtml = (s) => str(s)
  .replace(/<br\s*\/?>|<\/(p|li|div)>/gi, "\n").replace(/<[^>]+>/g, "")
  .replace(/&nbsp;/g, " ").replace(/&lt;/g, "<").replace(/&gt;/g, ">").replace(/&quot;/g, '"')
  .replace(/&#0?39;|&apos;/g, "'").replace(/&deg;/g, "°").replace(/&ndash;/g, "–")
  .replace(/&auml;/g, "ä").replace(/&ouml;/g, "ö").replace(/&uuml;/g, "ü").replace(/&szlig;/g, "ß")
  .replace(/&#(\d+);/g, (_, n) => String.fromCodePoint(Math.min(+n, 0x10ffff))).replace(/&amp;/g, "&").trim();

/** Menge in Gramm (1 ml Wasser = 1 g). */
function grams(text) {
  const m = /(\d+(?:[.,]\d+)?)\s*(kg|g|gr|gramm|grams?|ml|milliliters?|millilitres?|l|liters?|litres?)(?![\p{L}])/iu.exec(text);
  if (!m) return 0;
  return num(m[1]) * (/^(kg|l|liters?|litres?)$/i.test(m[2]) ? 1000 : 1);
}

function seconds(text) {
  const both = /(\d+)\s*(?:min\p{L}*|m)\.?\s*(?:und|and|,)?\s*(\d+)\s*s(?:ek\p{L}*|ec\p{L}*)?(?![\p{L}])/iu.exec(text);
  if (both) return +both[1] * 60 + +both[2];
  const one = /(\d+(?:[.,]\d+)?)\s*(stunden?|hours?|h|minuten?|minutes?|mins?|sekunden?|seconds?|sek|secs?|s)(?![\p{L}])/iu.exec(text);
  if (!one) return 0;
  const unit = one[2].toLowerCase();
  return Math.round(num(one[1]) * (/^(st|h)/.test(unit) ? 3600 : /^m/.test(unit) ? 60 : 1));
}

function temperature(text) {
  const c = /(\d{2,3})(?:\s*[–-]\s*\d{2,3})?\s*°\s*C/i.exec(text) || /(\d{2,3})\s*(?:Grad|degrees)(?!\s*F)/i.exec(text);
  if (c && +c[1] <= 100) return +c[1];
  const f = /(\d{3})\s*°\s*F/i.exec(text);
  return f ? Math.min(100, Math.round(((+f[1] - 32) * 5) / 9)) : 0;
}

const PHASE = /^([\s\S]*?)\s*\((\d+):(\d\d)\s*[–-]\s*(\d+):(\d\d)(?:,\s*\+(\d+(?:[.,]\d+)?)\s*g[^)]*)?\)(?::\s*([\s\S]*))?$/;

/** Ein Arbeitsschritt als Brühphase. `soFar` ist das bisher gegossene Wasser. */
function phaseOf(step, index, soFar) {
  const text = unescapeHtml(step.text);
  const own = PHASE.exec(text);
  if (own) {
    return {
      known: true,
      phase: {
        step: index + 1, title: own[1] || step.name || `${index + 1}.`, water_add_g: own[6] ? num(own[6]) : 0,
        duration_sec: +own[4] * 60 + +own[5] - (+own[2] * 60 + +own[3]), instruction: str(own[7]),
      },
    };
  }
  const target = /(?:\bbis(?:\s+(?:auf|zu))?|\bauf|\bup\s+to|\bto|\buntil|→)\s+(?:insgesamt\s+|total\s+(?:of\s+)?)?(\d+(?:[.,]\d+)?\s*(?:g|gr|gramm|grams?|ml))(?![\p{L}])/iu.exec(text);
  let water = 0;
  if (target) water = Math.max(0, grams(target[1]) - soFar);
  else if (WATER.test(text) || /gie(ß|ss)|\bpour|aufguss|bloom/i.test(text)) {
    // „15 g Kaffee“ im selben Satz ist kein Wasser.
    water = grams(text.replace(/\d+(?:[.,]\d+)?\s*(?:g|gramm|grams?)\s+(?:of\s+)?(?:\p{L}+\s+)?(?:kaffee|coffee|espresso|bohnen|beans)\p{L}*/giu, ""));
  }
  const duration = seconds(text);
  const first = text.split(/[.:!\n]/)[0].trim();
  const title = str(step.name) || (first.length <= 40 ? first : `${first.slice(0, 38).replace(/\s+\S*$/, "")} …`);
  return {
    known: duration > 0,
    phase: { step: index + 1, title: title || `${index + 1}.`, water_add_g: round1(water), duration_sec: duration || 30, instruction: text },
  };
}

/** Baut aus Text-Angaben ein BrewList-Rezept und sammelt, was geraten ist. */
function build({ name, author, description, hints, ingredients, steps }) {
  const warnings = [];
  const everything = [name, hints, description, ...ingredients, ...steps.map((s) => `${s.name || ""} ${s.text}`)].join("\n");

  const coffee = ingredients.find((i) => COFFEE.test(i) && grams(i) > 0);
  const waterRow = ingredients.find((i) => WATER.test(i) && grams(i) > 0);
  let dose = coffee ? grams(coffee) : 0;
  if (!dose) {
    const inText = /(\d+(?:[.,]\d+)?)\s*(?:g|gramm|grams?)\s+(?:of\s+)?(?:\p{L}+\s+)?(?:kaffee|coffee|espresso|bohnen|beans)/iu.exec(everything);
    dose = inText ? num(inText[1]) : 0;
  }

  const phases = [];
  let poured = 0;
  let guessed = false;
  steps.filter((s) => str(s.text) || str(s.name)).forEach((s) => {
    const { phase, known } = phaseOf({ name: str(s.name), text: str(s.text) || str(s.name) }, phases.length, poured);
    poured = round1(poured + phase.water_add_g);
    if (!known) guessed = true;
    phases.push(phase);
  });
  const water = waterRow ? grams(waterRow) : poured;
  if (!poured && water && phases.length) phases[0].water_add_g = round1(water);

  if (!dose) warnings.push("no_dose");
  if (!water) warnings.push("no_water");
  if (guessed) warnings.push("guessed_times");
  dose = round1(dose || 15);
  const ratio = water ? Math.round((water / dose) * 100) / 100 : 16;

  let method = Object.keys(METHODS).find((m) => METHODS[m].test(`${name}\n${hints}`)) || Object.keys(METHODS).find((m) => METHODS[m].test(everything));
  if (!method) {
    method = "other";
    warnings.push("no_method");
  }
  const recipe = clean({
    name, author, method, default_dose_g: dose, default_ratio: ratio, water_temp_c: temperature(everything) || (method === "espresso" ? 93 : 94), description, phases,
  });
  return { recipe, warnings };
}

/** Bringt fremde Werte in die Grenzen der Collection. */
function clean(r) {
  const n = (v, fallback, max) => {
    const x = typeof v === "number" ? v : parseFloat(v);
    return isFinite(x) && x >= 0 ? Math.min(x, max) : fallback;
  };
  const name = str(r.name).slice(0, 200);
  if (!name) throw new BadRequestError("The recipe has no name.");
  return {
    name,
    author: str(r.author).slice(0, 200),
    method: METHOD_LABELS[r.method] ? r.method : "other",
    default_dose_g: n(r.default_dose_g, 15, 5000),
    default_ratio: n(r.default_ratio, 16, 1000),
    water_temp_c: n(r.water_temp_c, 93, 100),
    description: str(r.description).slice(0, 2000),
    phases: list(r.phases).slice(0, 60).filter((p) => p && typeof p === "object").map((p, i) => ({
      step: i + 1, title: str(p.title).slice(0, 200), water_add_g: n(p.water_add_g, 0, 10000),
      duration_sec: Math.round(n(p.duration_sec, 0, 172800)), instruction: str(p.instruction).slice(0, 1000),
    })),
  };
}

function schemaSteps(v) {
  if (typeof v === "string") return unescapeHtml(v).split(/\n+/).map((text) => ({ text: text.trim() })).filter((s) => s.text);
  return list(v).flatMap((s) => {
    if (typeof s === "string") return [{ text: s }];
    if (!s || typeof s !== "object") return [];
    if (s.itemListElement) return schemaSteps(s.itemListElement);
    return [{ name: str(s.name || s.title || s.summary), text: str(s.text) }];
  });
}

/** Zutat als Text; Mealie liefert Objekte statt Text. */
function ingredientText(i) {
  if (typeof i === "string") return unescapeHtml(i);
  if (!i || typeof i !== "object") return "";
  const nameOf = (x) => str(x && typeof x === "object" ? x.name : x);
  return str(i.display) || [i.quantity ?? i.amount, nameOf(i.unit), nameOf(i.food) || nameOf(i.name), i.note].map(str).filter(Boolean).join(" ");
}

function fromSchema(o) {
  if (o.brewlist && typeof o.brewlist === "object" && o.brewlist.name) return { recipe: clean(o.brewlist), warnings: [] };
  const author = list(o.author).map((a) => (a && typeof a === "object" ? a.name : a)).map(str).filter(Boolean).join(", ");
  const words = (v) => list(v).map((x) => (x && typeof x === "object" ? x.name : x)).map(str).join(" ");
  return build({
    name: unescapeHtml(list(o.name)[0]), author, description: unescapeHtml(o.description),
    hints: [words(o.keywords), words(o.recipeCategory), words(o.tool), words(o.tags)].join(" "),
    ingredients: list(o.recipeIngredient || o.ingredients).map(ingredientText),
    steps: schemaSteps(o.recipeInstructions),
  });
}

function fromTandoor(o) {
  const steps = o.steps.slice().sort((a, b) => (a.order || 0) - (b.order || 0));
  return build({
    name: str(o.name), author: "", description: str(o.description),
    hints: list(o.keywords).map((k) => str(k.name || k.label || k)).join(" "),
    ingredients: steps.flatMap((s) => list(s.ingredients)).map(ingredientText),
    steps: steps.map((s) => ({
      name: str(s.name),
      text: str(s.instruction) + (s.time > 0 && !PHASE.test(str(s.instruction)) && !seconds(str(s.instruction)) ? ` (${s.time} min)` : ""),
    })),
  });
}

/** Findet Rezepte in beliebig verschachteltem JSON (Listen, @graph, Hüllen). */
function collect(o, out, depth) {
  if (!o || typeof o !== "object" || depth > 6 || out.length >= 200) return;
  if (Array.isArray(o)) {
    o.forEach((x) => collect(x, out, depth + 1));
  } else if (list(o["@type"]).includes("Recipe") || o.recipeInstructions || o.recipeIngredient) {
    out.push(fromSchema(o));
  } else if (Array.isArray(o.steps) && o.name) {
    out.push(fromTandoor(o));
  } else if (Array.isArray(o.phases) && o.name) {
    out.push({ recipe: clean(o), warnings: [] });
  } else {
    for (const key of ["recipes", "@graph", "mainEntity", "itemListElement", "item", "items", "recipe"]) collect(o[key], out, depth + 1);
  }
}

/** Liest Rezepte aus Text (JSON oder HTML) oder einem bereits gelesenen Objekt. */
function parse(input) {
  const out = [];
  if (typeof input === "string") {
    const text = input.replace(/^\uFEFF/, "").trim();
    let json;
    try {
      json = JSON.parse(text);
    } catch (_) {
      json = undefined;
    }
    if (json !== undefined) {
      collect(json, out, 0);
    } else {
      const scripts = /<script[^>]*application\/ld\+json[^>]*>([\s\S]*?)<\/script>/gi;
      for (let m = scripts.exec(text); m; m = scripts.exec(text)) {
        try {
          collect(JSON.parse(m[1].trim()), out, 0);
        } catch (err) {
          if (err instanceof BadRequestError) throw err; // sonst: kaputter Block, der nächste kann gut sein
        }
      }
    }
  } else {
    collect(input, out, 0);
  }
  if (!out.length) throw new BadRequestError("No recipe found. Supported: BrewList, schema.org (JSON-LD or HTML) and Tandoor.");
  return out;
}

/** Legt gelesene Rezepte an; `dryRun` zeigt nur, was entstehen würde. */
function importAll(app, input, dryRun) {
  const found = parse(input);
  if (dryRun) return found;
  const plain = require(`${__hooks}/lib/backup.js`).plain;
  const result = [];
  app.runInTransaction((tx) => {
    const collection = tx.findCollectionByNameOrId("recipes");
    for (const { recipe, warnings } of found) {
      const rec = new Record(collection);
      rec.load({ ...recipe, is_preset: false });
      tx.save(rec);
      result.push({ recipe: plain(rec), warnings });
    }
  });
  return result;
}

function exportAs(rec, format, lang) {
  const r = fromRecord(rec);
  switch (format || "brewlist") {
    case "brewlist": return toBrewList([r]);
    case "schema": return toSchema(r, lang);
    case "tandoor": return toTandoor(r, lang);
    case "html": return toHtml(r, lang);
    default: throw new BadRequestError("Unknown format. Use brewlist, schema, tandoor or html.");
  }
}

module.exports = { exportAs, importAll, parse, fromRecord };
