/// <reference path="../pb_data/types.d.ts" />

// Neue Aufgabe: Das Intervall läuft ab jetzt.
onRecordCreate((e) => {
  const { isRestore } = require(`${__hooks}/lib/stock.js`);
  if (!isRestore(e.record) && !e.record.getString("last_done_at")) e.record.set("last_done_at", new Date().toISOString());
  e.next();
}, "maintenance");
