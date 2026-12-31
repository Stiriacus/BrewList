/// <reference path="../pb_data/types.d.ts" />

// BrewList – Grundschema: roasters, coffees, recipes, brews, shopping_list.
// API-Rules sind leer (= öffentlich), weil die App für den Betrieb im eigenen
// Homelab gedacht ist. Zugriffsschutz übernimmt der Reverse-Proxy
// (siehe README, Abschnitt „Zugriffsschutz“).

const OPEN = {
  listRule: "",
  viewRule: "",
  createRule: "",
  updateRule: "",
  deleteRule: "",
};

const timestamps = [
  { name: "created", type: "autodate", onCreate: true, onUpdate: false },
  { name: "updated", type: "autodate", onCreate: true, onUpdate: true },
];

const imageField = {
  name: "image",
  type: "file",
  maxSelect: 1,
  maxSize: 5 * 1024 * 1024,
  mimeTypes: ["image/jpeg", "image/png", "image/webp"],
  thumbs: ["400x0", "800x0"],
};

migrate(
  (app) => {
    // ---------------------------------------------------------------- roasters
    const roasters = new Collection({
      type: "base",
      name: "roasters",
      ...OPEN,
      fields: [
        { name: "name", type: "text", required: true, max: 200 },
        { name: "country", type: "text", max: 100 },
        { name: "city", type: "text", max: 100 },
        { name: "latitude", type: "number", min: -90, max: 90 },
        { name: "longitude", type: "number", min: -180, max: 180 },
        { name: "focus", type: "text", max: 200 },
        { name: "philosophy", type: "text", max: 5000 },
        { name: "website", type: "url" },
        imageField,
        ...timestamps,
      ],
      indexes: ["CREATE INDEX idx_roasters_name ON roasters (name)"],
    });
    app.save(roasters);

    // ----------------------------------------------------------------- coffees
    const coffees = new Collection({
      type: "base",
      name: "coffees",
      ...OPEN,
      fields: [
        { name: "name", type: "text", required: true, max: 200 },
        { name: "roaster_name", type: "text", max: 200 },
        {
          name: "roaster_id",
          type: "relation",
          collectionId: roasters.id,
          maxSelect: 1,
          cascadeDelete: false,
        },
        { name: "origin_country", type: "text", max: 100 },
        { name: "origin_region", type: "text", max: 100 },
        { name: "altitude", type: "text", max: 50 },
        {
          name: "process",
          type: "select",
          maxSelect: 1,
          values: ["washed", "natural", "honey", "anaerobic", "other"],
        },
        {
          name: "roast_level",
          type: "select",
          maxSelect: 1,
          values: ["light", "medium", "dark", "omni"],
        },
        { name: "tasting_notes", type: "json", maxSize: 20000 },
        { name: "purchase_date", type: "date" },
        { name: "roast_date", type: "date" },
        { name: "bag_size_g", type: "number", min: 0 },
        { name: "remaining_g", type: "number" },
        { name: "price_eur", type: "number", min: 0 },
        {
          name: "status",
          type: "select",
          maxSelect: 1,
          values: ["active", "stock", "empty"],
        },
        { name: "is_favorite", type: "bool" },
        imageField,
        { name: "external_source_id", type: "text", max: 200 },
        ...timestamps,
      ],
      indexes: [
        "CREATE INDEX idx_coffees_status ON coffees (status)",
        "CREATE INDEX idx_coffees_roaster ON coffees (roaster_id)",
      ],
    });
    app.save(coffees);

    // ----------------------------------------------------------------- recipes
    const methods = ["v60", "espresso", "aeropress", "chemex", "french_press", "vollautomat", "other"];
    const recipes = new Collection({
      type: "base",
      name: "recipes",
      ...OPEN,
      fields: [
        { name: "name", type: "text", required: true, max: 200 },
        { name: "author", type: "text", max: 200 },
        { name: "method", type: "select", maxSelect: 1, values: methods },
        { name: "default_dose_g", type: "number", min: 0 },
        { name: "default_ratio", type: "number", min: 0 },
        { name: "water_temp_c", type: "number", min: 0, max: 100 },
        { name: "is_preset", type: "bool" },
        { name: "description", type: "text", max: 2000 },
        { name: "phases", type: "json", maxSize: 50000 },
        ...timestamps,
      ],
    });
    app.save(recipes);

    // ------------------------------------------------------------------- brews
    const brews = new Collection({
      type: "base",
      name: "brews",
      ...OPEN,
      fields: [
        {
          name: "coffee_id",
          type: "relation",
          required: true,
          collectionId: coffees.id,
          maxSelect: 1,
          cascadeDelete: true,
        },
        {
          name: "recipe_id",
          type: "relation",
          collectionId: recipes.id,
          maxSelect: 1,
          cascadeDelete: false,
        },
        { name: "brewed_at", type: "date", required: true },
        { name: "method", type: "select", maxSelect: 1, values: methods },
        { name: "dose_g", type: "number", min: 0 },
        { name: "water_g", type: "number", min: 0 },
        { name: "ratio", type: "number", min: 0 },
        { name: "water_temp_c", type: "number", min: 0, max: 100 },
        { name: "grinder", type: "text", max: 100 },
        { name: "grind_setting", type: "text", max: 100 },
        { name: "brew_time_sec", type: "number", min: 0, onlyInt: true },
        { name: "rating", type: "number", min: 0, max: 5 },
        { name: "acidity", type: "number", min: 0, max: 5, onlyInt: true },
        { name: "sweetness", type: "number", min: 0, max: 5, onlyInt: true },
        { name: "body", type: "number", min: 0, max: 5, onlyInt: true },
        { name: "bitterness", type: "number", min: 0, max: 5, onlyInt: true },
        { name: "aroma", type: "number", min: 0, max: 5, onlyInt: true },
        { name: "notes", type: "text", max: 5000 },
        ...timestamps,
      ],
      indexes: [
        "CREATE INDEX idx_brews_brewed_at ON brews (brewed_at)",
        "CREATE INDEX idx_brews_coffee ON brews (coffee_id)",
      ],
    });
    app.save(brews);

    // ----------------------------------------------------------- shopping_list
    const shopping = new Collection({
      type: "base",
      name: "shopping_list",
      ...OPEN,
      fields: [
        { name: "coffee_name", type: "text", required: true, max: 200 },
        { name: "roaster_name", type: "text", max: 200 },
        {
          name: "coffee_id",
          type: "relation",
          collectionId: coffees.id,
          maxSelect: 1,
          cascadeDelete: false,
        },
        { name: "target_size_g", type: "number", min: 0 },
        { name: "notes", type: "text", max: 1000 },
        { name: "is_checked", type: "bool" },
        ...timestamps,
      ],
    });
    app.save(shopping);
  },
  (app) => {
    for (const name of ["shopping_list", "brews", "recipes", "coffees", "roasters"]) {
      try {
        app.delete(app.findCollectionByNameOrId(name));
      } catch (_) {}
    }
  },
);
