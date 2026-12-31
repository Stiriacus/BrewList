/// <reference path="../pb_data/types.d.ts" />

// Es gibt nur einen Einstellungs-Eintrag. Ein zweiter scheitert an der ID.
onRecordCreate((e) => {
  e.record.set("id", "brewlistsetting");
  e.next();
}, "app_settings");
