/// <reference path="../pb_data/types.d.ts" />

// BrewList – Seed-Daten: Preset-Rezepte (Barista-Klassiker) und Beispiel-Röstereien.
// Koordinaten sind ungefähre Stadt-/Bezirkskoordinaten.

const PRESET_RECIPES = [
  {
    name: "James Hoffmann 1-Cup V60",
    author: "James Hoffmann",
    method: "v60",
    default_dose_g: 15,
    default_ratio: 16.67,
    water_temp_c: 96,
    description: "Sehr fein gemahlen, kurze Aufgüsse in 50-g-Schritten, sanft schwenken.",
    phases: [
      { step: 1, title: "Blooming", water_add_g: 50, duration_sec: 45, instruction: "Gleichmäßig benetzen & kräftig schwenken" },
      { step: 2, title: "1. Aufguss", water_add_g: 50, duration_sec: 20, instruction: "Langsam bis 100 g gießen" },
      { step: 3, title: "2. Aufguss", water_add_g: 50, duration_sec: 20, instruction: "Kreisend bis 150 g gießen" },
      { step: 4, title: "3. Aufguss", water_add_g: 50, duration_sec: 20, instruction: "Kreisend bis 200 g gießen" },
      { step: 5, title: "4. Aufguss", water_add_g: 50, duration_sec: 20, instruction: "Bis 250 g gießen, dann sanft schwenken" },
      { step: 6, title: "Drawdown", water_add_g: 0, duration_sec: 55, instruction: "Vollständig abtropfen lassen" },
    ],
  },
  {
    name: "Tetsu Kasuya 4:6 Methode",
    author: "Tetsu Kasuya",
    method: "v60",
    default_dose_g: 20,
    default_ratio: 15,
    water_temp_c: 92,
    description: "Erste 40 % steuern Süße/Säure, letzte 60 % die Stärke. Grob mahlen.",
    phases: [
      { step: 1, title: "1. Aufguss (Süße/Säure)", water_add_g: 60, duration_sec: 45, instruction: "60 g zügig aufgießen" },
      { step: 2, title: "2. Aufguss (Süße/Säure)", water_add_g: 60, duration_sec: 45, instruction: "Auf 120 g auffüllen" },
      { step: 3, title: "3. Aufguss (Stärke)", water_add_g: 60, duration_sec: 45, instruction: "Auf 180 g auffüllen" },
      { step: 4, title: "4. Aufguss (Stärke)", water_add_g: 60, duration_sec: 45, instruction: "Auf 240 g auffüllen" },
      { step: 5, title: "5. Aufguss (Stärke)", water_add_g: 60, duration_sec: 30, instruction: "Auf 300 g auffüllen" },
      { step: 6, title: "Drawdown", water_add_g: 0, duration_sec: 30, instruction: "Bei 3:30 Dripper abnehmen" },
    ],
  },
  {
    name: "AeroPress Inverted",
    author: "Klassiker",
    method: "aeropress",
    default_dose_g: 15,
    default_ratio: 14,
    water_temp_c: 85,
    description: "Umgedreht aufbauen, Filter vorspülen, mittelfein mahlen.",
    phases: [
      { step: 1, title: "Blooming", water_add_g: 30, duration_sec: 30, instruction: "Kaffee benetzen & umrühren" },
      { step: 2, title: "Auffüllen", water_add_g: 180, duration_sec: 15, instruction: "Bis 210 g auffüllen" },
      { step: 3, title: "Ziehen lassen", water_add_g: 0, duration_sec: 75, instruction: "Deckel aufsetzen, ziehen lassen" },
      { step: 4, title: "Umdrehen & Pressen", water_add_g: 0, duration_sec: 30, instruction: "Vorsichtig wenden, gleichmäßig pressen" },
    ],
  },
  {
    name: "Standard Espresso 1:2",
    author: "Klassiker",
    method: "espresso",
    default_dose_g: 18,
    default_ratio: 2,
    water_temp_c: 93,
    description: "18 g rein, 36 g raus in 25–30 Sekunden.",
    phases: [
      { step: 1, title: "Pre-Infusion", water_add_g: 4, duration_sec: 6, instruction: "Puck sanft benetzen" },
      { step: 2, title: "Extraktion", water_add_g: 32, duration_sec: 22, instruction: "Bis 36 g im Becher" },
    ],
  },
  {
    name: "Chemex Klassisch",
    author: "Klassiker",
    method: "chemex",
    default_dose_g: 30,
    default_ratio: 16.67,
    water_temp_c: 94,
    description: "Mittelgrob mahlen, Papierfilter gründlich vorspülen.",
    phases: [
      { step: 1, title: "Blooming", water_add_g: 90, duration_sec: 45, instruction: "Gleichmäßig benetzen" },
      { step: 2, title: "1. Aufguss", water_add_g: 160, duration_sec: 45, instruction: "Kreisend bis 250 g" },
      { step: 3, title: "2. Aufguss", water_add_g: 250, duration_sec: 60, instruction: "Bis 500 g gießen" },
      { step: 4, title: "Drawdown", water_add_g: 0, duration_sec: 90, instruction: "Vollständig abtropfen lassen" },
    ],
  },
  {
    name: "French Press Ohne Satz",
    author: "James Hoffmann",
    method: "french_press",
    default_dose_g: 30,
    default_ratio: 16.67,
    water_temp_c: 96,
    description: "Mittel mahlen, Kruste brechen, Schaum abschöpfen, lange ruhen lassen.",
    phases: [
      { step: 1, title: "Aufgießen", water_add_g: 500, duration_sec: 20, instruction: "Komplette Wassermenge aufgießen" },
      { step: 2, title: "Ziehen lassen", water_add_g: 0, duration_sec: 220, instruction: "4 Minuten ziehen lassen" },
      { step: 3, title: "Kruste brechen", water_add_g: 0, duration_sec: 30, instruction: "Umrühren, Schaum abschöpfen" },
      { step: 4, title: "Ruhen", water_add_g: 0, duration_sec: 300, instruction: "Weitere 5 Min. ruhen, nur bis zum Kaffee drücken" },
    ],
  },
];

const ROASTERS = [
  { name: "The Barn", country: "Deutschland", city: "Berlin", latitude: 52.5304, longitude: 13.4015, focus: "Helle Röstungen, Single Origins", philosophy: "Rohkaffee direkt von Farmen, transparent bezogen und hell geröstet, damit der Charakter der Herkunft im Vordergrund steht.", website: "https://thebarn.de" },
  { name: "Bonanza Coffee", country: "Deutschland", city: "Berlin", latitude: 52.5398, longitude: 13.4127, focus: "Saisonale Filterkaffees", philosophy: "Saisonale Kaffees mit klarer, süßer Tasse – geröstet für Filter und Espresso.", website: "https://bonanzacoffee.de" },
  { name: "Five Elephant", country: "Deutschland", city: "Berlin", latitude: 52.4986, longitude: 13.4428, focus: "Espresso & Filter", philosophy: "Rösterei und Café mit Fokus auf ausgewogene, zugängliche Specialty-Kaffees.", website: "https://fiveelephant.com" },
  { name: "Quijote Kaffee", country: "Deutschland", city: "Hamburg", latitude: 53.5638, longitude: 9.9567, focus: "Fairer Direkthandel", philosophy: "Kollektiv-Rösterei mit langfristigen Handelsbeziehungen zu Kooperativen.", website: "https://quijote-kaffee.de" },
  { name: "Elbgold", country: "Deutschland", city: "Hamburg", latitude: 53.5563, longitude: 9.9664, focus: "Specialty Espresso", philosophy: "Hamburger Rösterei mit eigenen Cafés und Fokus auf Qualität vom Feld bis zur Tasse.", website: "https://elbgold.com" },
  { name: "Tim Wendelboe", country: "Norwegen", city: "Oslo", latitude: 59.9233, longitude: 10.759, focus: "Sehr helle nordische Röstung", philosophy: "Nordischer Röststil: sehr hell, transparent und fruchtbetont.", website: "https://timwendelboe.no" },
  { name: "La Cabra", country: "Dänemark", city: "Aarhus", latitude: 56.1572, longitude: 10.2107, focus: "Helle Röstungen, klare Tasse", philosophy: "Skandinavische Rösterei mit Fokus auf Klarheit und Süße in der Tasse.", website: "https://lacabra.dk" },
  { name: "Square Mile", country: "Vereinigtes Königreich", city: "London", latitude: 51.5287, longitude: -0.056, focus: "Espresso-Blends & Saisonales", philosophy: "Londoner Rösterei mit saisonalen Blends und Single Origins.", website: "https://squaremilecoffee.com" },
];

migrate(
  (app) => {
    const recipes = app.findCollectionByNameOrId("recipes");
    for (const r of PRESET_RECIPES) {
      const rec = new Record(recipes);
      rec.load({ ...r, is_preset: true });
      app.save(rec);
    }

    const roasters = app.findCollectionByNameOrId("roasters");
    for (const r of ROASTERS) {
      const rec = new Record(roasters);
      rec.load(r);
      app.save(rec);
    }
  },
  (app) => {
    for (const r of PRESET_RECIPES) {
      try {
        app.delete(app.findFirstRecordByData("recipes", "name", r.name));
      } catch (_) {}
    }
    for (const r of ROASTERS) {
      try {
        app.delete(app.findFirstRecordByData("roasters", "name", r.name));
      } catch (_) {}
    }
  },
);
