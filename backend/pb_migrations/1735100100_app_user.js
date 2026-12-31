/// <reference path="../pb_data/types.d.ts" />

// Konto für den optionalen Passwortschutz. Es wird beim Start aus
// BREWLIST_PASSWORD angelegt (siehe pb_hooks/lib/auth.js). Alle Regeln sind
// gesperrt: Niemand kann sich selbst registrieren.
migrate(
  (app) => {
    app.save(new Collection({
      type: "auth",
      name: "app_users",
      listRule: null,
      viewRule: null,
      createRule: null,
      updateRule: null,
      deleteRule: null,
      fields: [{ name: "username", type: "text", required: true, max: 50 }],
      indexes: ["CREATE UNIQUE INDEX idx_app_users_username ON app_users (username)"],
      passwordAuth: { enabled: true, identityFields: ["username"] },
      authToken: { duration: 60 * 60 * 24 * 90 }, // 90 Tage angemeldet bleiben
    }));
  },
  (app) => app.delete(app.findCollectionByNameOrId("app_users")),
);
