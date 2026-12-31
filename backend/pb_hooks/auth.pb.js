/// <reference path="../pb_data/types.d.ts" />

// Schlägt die Einrichtung fehl, startet der Server nicht – besser als
// versehentlich ungeschützt.
onBootstrap((e) => {
  e.next();
  e.app.runAllMigrations(); // passiert sonst erst nach diesem Hook
  const auth = require(`${__hooks}/lib/auth.js`);
  auth.setup(e.app);
});

routerUse((e) => {
  const auth = require(`${__hooks}/lib/auth.js`);
  auth.applyApiKey(e);
  return e.next();
});

// Ohne Anmeldung lesbar: Die App fragt hier, ob ein Login nötig ist.
routerAdd("GET", "/api/brewlist/info", (e) => {
  const auth = require(`${__hooks}/lib/auth.js`);
  return e.json(200, {
    app: "BrewList",
    login_required: auth.isProtected(),
    password_login: auth.password() !== "",
    authenticated: auth.isAllowed(e),
  });
});
