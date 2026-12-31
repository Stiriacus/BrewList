/// <reference path="../pb_data/types.d.ts" />

// Jeder Handler läuft in einer eigenen Umgebung, deshalb das require je Handler.

onRecordCreate((e) => {
  const stock = require(`${__hooks}/lib/stock.js`);
  require(`${__hooks}/lib/brewing.js`).derive(e.record);
  stock.inTransaction(e, (tx) => stock.onBrewCreate(tx, e.record));
}, "brews");

onRecordUpdate((e) => {
  const stock = require(`${__hooks}/lib/stock.js`);
  require(`${__hooks}/lib/brewing.js`).derive(e.record);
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
  require(`${__hooks}/lib/stock.js`).onBagUpdate(e.record);
  e.next();
}, "bags");

onRecordCreate((e) => {
  const stock = require(`${__hooks}/lib/stock.js`);
  stock.inTransaction(e, (tx) => stock.onAdjustmentSave(tx, e.record, true));
}, "stock_adjustments");

onRecordUpdate((e) => {
  const stock = require(`${__hooks}/lib/stock.js`);
  stock.inTransaction(e, (tx) => stock.onAdjustmentSave(tx, e.record, false));
}, "stock_adjustments");

onRecordDelete((e) => {
  const stock = require(`${__hooks}/lib/stock.js`);
  stock.inTransaction(e, (tx) => stock.onAdjustmentDelete(tx, e.record));
}, "stock_adjustments");
