/// <reference path="../pb_data/types.d.ts" />

// Jeder Handler läuft in einer eigenen Umgebung, deshalb das require je Handler.

onRecordCreate((e) => {
  const stock = require(`${__hooks}/lib/stock.js`);
  stock.inTransaction(e, (tx) => stock.onBrewCreate(tx, e.record));
}, "brews");

onRecordUpdate((e) => {
  const stock = require(`${__hooks}/lib/stock.js`);
  stock.inTransaction(e, (tx) => stock.onBrewUpdate(tx, e.record));
}, "brews");

onRecordDelete((e) => {
  const stock = require(`${__hooks}/lib/stock.js`);
  stock.inTransaction(e, (tx) => stock.onBrewDelete(tx, e.record));
}, "brews");

// Eine Packung ohne Angaben zum Rest ist voll, „leer“ bedeutet 0 g.
onRecordCreate((e) => {
  const { isRestore } = require(`${__hooks}/lib/stock.js`);
  const r = e.record;
  if (!isRestore(r)) {
    if (!r.getString("status")) r.set("status", "stock");
    if (r.getString("status") === "empty") r.set("remaining_g", 0);
    else if (r.getFloat("remaining_g") === 0) r.set("remaining_g", r.getFloat("size_g"));
  }
  e.next();
}, "bags");

onRecordUpdate((e) => {
  const r = e.record;
  if (r.getString("status") === "empty" && r.original().getString("status") !== "empty") r.set("remaining_g", 0);
  e.next();
}, "bags");
