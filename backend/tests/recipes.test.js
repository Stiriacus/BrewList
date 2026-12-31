const test = require("node:test");
const assert = require("node:assert/strict");
const { startServer } = require("./server.js");

const URL_ = "/api/brewlist/recipes";

test("Rezepte austauschen", async (t) => {
  const s = await startServer();
  t.after(() => s.stop());
  const core = (r) => {
    const { name, method, default_dose_g, water_temp_c, phases } = r;
    return { name, method, default_dose_g, water_temp_c, phases: phases.map(({ step, title, water_add_g, duration_sec, instruction }) => ({ step, title, water_add_g, duration_sec, instruction })) };
  };
  const parse = async (body) => (await s.api("POST", `${URL_}/import?dry_run=1`, body)).results;
  const presets = await s.list("recipes");
  const hoffmann = presets.find((r) => r.name.includes("Hoffmann 1-Cup"));

  await t.test("alle Presets: jedes Format hin und zurück", async () => {
    for (const p of presets) {
      for (const lang of ["de", "en"]) {
        const get = (format) => s.api("GET", `${URL_}/${p.id}/export?format=${format}&lang=${lang}`);
        const [own, schema, tandoor] = [await get("brewlist"), await get("schema"), await get("tandoor")];
        assert.deepEqual(core((await parse(own))[0].recipe), core(p));
        assert.deepEqual(core((await parse({ text: JSON.stringify(schema) }))[0].recipe), core(p));
        // Ohne das eigene Feld, also so, wie es eine andere App zurückgibt.
        delete schema.brewlist;
        for (const foreign of [schema, tandoor]) {
          const [{ recipe, warnings }] = await parse(foreign);
          assert.deepEqual(core(recipe), core(p), `${p.name} ${lang}`);
          assert.deepEqual(warnings, []);
        }
      }
    }
  });

  await t.test("HTML: eingebettetes Rezept, Sonderzeichen sicher", async () => {
    const evil = await s.create("recipes", { name: 'A </script><script>alert("1")</script>', method: "v60", default_dose_g: 15, default_ratio: 16, water_temp_c: 93, phases: [{ step: 1, title: "<b>x</b>", water_add_g: 240, duration_sec: 60, instruction: "" }] });
    const res = await fetch(`${s.base}${URL_}/${evil.id}/export?format=html`);
    const html = await res.text();
    assert.match(res.headers.get("content-type"), /text\/html/);
    assert.equal(html.match(/<script/g).length, 1);
    assert.equal((await parse({ text: html }))[0].recipe.name, evil.name);
    await s.remove("recipes", evil.id);
  });

  await t.test("fremde Webseite: Mengen, Temperatur, Zeiten aus Text", async () => {
    const page = `<html><script type="application/ld+json">kaputt</script><script type='application/ld+json'>{"@context":"https://schema.org","@graph":[{"@type":"WebPage"},{"@type":["Recipe"],
      "name":"Pour Over f&uuml;r Zwei","author":[{"name":"Anna"}],"recipeIngredient":["30 g Kaffeebohnen, frisch","0,5 l Wasser (94 °C)"],
      "recipeInstructions":[{"@type":"HowToSection","itemListElement":[
        {"@type":"HowToStep","text":"30 g Kaffee mahlen und einfüllen, das dauert 1 Minute."},
        {"@type":"HowToStep","text":"Mit 60 ml Wasser übergießen und 45 Sekunden warten."},
        {"@type":"HowToStep","text":"Langsam bis 300 g aufgießen (1 min 15 s)."},
        {"@type":"HowToStep","text":"Rest bis auf 500 g zugeben."}]}]}]}</script></html>`;
    const [{ recipe: r, warnings }] = await parse({ text: page });
    assert.deepEqual([r.name, r.author, r.method, r.default_dose_g, r.default_ratio, r.water_temp_c], ["Pour Over für Zwei", "Anna", "v60", 30, 16.67, 94]);
    assert.deepEqual(r.phases.map((p) => [p.water_add_g, p.duration_sec]), [[0, 60], [60, 45], [240, 75], [200, 30]]);
    assert.deepEqual(warnings, ["guessed_times"]);
  });

  await t.test("Mealie-Objekte, Fahrenheit, fehlende Angaben", async () => {
    const [{ recipe: r }] = await parse({ name: "Morning AeroPress", recipeIngredient: [{ quantity: 14, unit: { name: "g" }, food: { name: "coffee" } }, { display: "200 ml water" }], recipeInstructions: [{ title: "", text: "Pour water at 185°F and wait 2 minutes" }] });
    assert.deepEqual([r.method, r.default_dose_g, r.water_temp_c, r.phases[0].water_add_g, r.phases[0].duration_sec], ["aeropress", 14, 85, 200, 120]);
    const [{ warnings }] = await parse({ "@type": "Recipe", name: "Kuchen", recipeInstructions: "Backen" });
    assert.deepEqual(warnings, ["no_dose", "no_water", "guessed_times", "no_method"]);
  });

  await t.test("Import legt an, Vorschau nicht; Unbrauchbares wird abgelehnt", async () => {
    const own = await s.api("GET", `${URL_}/${hoffmann.id}/export`);
    const { results } = await s.api("POST", `${URL_}/import`, own);
    const saved = await s.get("recipes", results[0].recipe.id);
    assert.deepEqual([saved.name, saved.is_preset], [hoffmann.name, false]);
    assert.equal((await s.list("recipes")).length, presets.length + 1);
    for (const bad of [{ text: "hallo" }, { text: "{}" }, {}, { "@type": "Recipe" }]) {
      await assert.rejects(s.api("POST", `${URL_}/import`, bad), { status: 400 });
    }
    await assert.rejects(s.api("GET", `${URL_}/${hoffmann.id}/export?format=x`), { status: 400 });
    await assert.rejects(s.api("GET", `${URL_}/gibtsnicht/export`), { status: 404 });
  });
});
