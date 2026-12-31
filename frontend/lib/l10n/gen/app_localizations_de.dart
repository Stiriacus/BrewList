// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get brewsLogBrew => 'Brühung loggen';

  @override
  String get brewsLogTitle => 'Mein Brüh-Log';

  @override
  String get brewsEmptyTitle => 'Noch keine Brühungen';

  @override
  String get brewsEmptyMessage =>
      'Starte den Brüh-Assistenten oder logge eine Brühung direkt.';

  @override
  String get brewsToAssistant => 'Zum Brüh-Assistenten';

  @override
  String get brewsNoMatchesTitle => 'Keine Treffer';

  @override
  String get brewsNoMatchesMessage => 'Filter anpassen.';

  @override
  String get brewsFilterAllCoffees => 'Alle Sorten';

  @override
  String get brewsFilterCoffee => 'Sorte';

  @override
  String get brewsFilterAllMethods => 'Alle Methoden';

  @override
  String get brewsFilterAnyRating => 'Jede Bewertung';

  @override
  String brewsFilterMinRating(String rating) {
    return 'ab $rating ★';
  }

  @override
  String get brewsDeletedCoffee => 'Gelöschte Sorte';

  @override
  String get brewsDetailTitle => 'Brühung';

  @override
  String get brewsNotFound => 'Brühung nicht gefunden';

  @override
  String get brewsDeleteTitle => 'Brühung löschen?';

  @override
  String brewsDeleteMessage(String dose) {
    return 'Die Dosis von $dose wird dem Bestand wieder gutgeschrieben.';
  }

  @override
  String get brewsDeleted => 'Brühung gelöscht';

  @override
  String get brewsMoreActions => 'Weitere Aktionen';

  @override
  String get brewsGoToCoffee => 'Zur Sorte';

  @override
  String get brewsFlavorWheel => 'Geschmacksrad';

  @override
  String brewsFlavorWheelSemantics(String values) {
    return 'Geschmacksrad: $values';
  }

  @override
  String get brewsLegendThisBrew => 'Diese Brühung';

  @override
  String get brewsLegendCoffeeAverage => 'Ø dieser Sorte';

  @override
  String get brewsNoSensory =>
      'Keine Sensorik-Werte erfasst. Über „Bearbeiten“ ergänzen.';

  @override
  String get brewsParameters => 'Parameter';

  @override
  String get brewsDose => 'Dosis';

  @override
  String get brewsWater => 'Wasser';

  @override
  String get brewsRatio => 'Ratio';

  @override
  String get brewsTemperature => 'Temperatur';

  @override
  String get brewsBrewTimeTile => 'Durchlaufzeit';

  @override
  String get brewsGrindSize => 'Mahlgrad';

  @override
  String get brewsNotes => 'Notizen';

  @override
  String get brewsNoNotes => 'Keine Notizen.';

  @override
  String get brewsRepeatRecipe => 'Dieses Rezept wiederholen';

  @override
  String get brewsLogWithParams => 'Direkt mit diesen Parametern loggen';

  @override
  String get brewsAcidity => 'Säure';

  @override
  String get brewsSweetness => 'Süße';

  @override
  String get brewsBody => 'Körper';

  @override
  String get brewsBitterness => 'Bitterkeit';

  @override
  String get brewsAroma => 'Aroma';

  @override
  String get brewsEditTitle => 'Brühung bearbeiten';

  @override
  String get brewsNoBrewForCoffee =>
      'Für diese Sorte gibt es noch keine Brühung.';

  @override
  String brewsParamsApplied(String date) {
    return 'Parameter vom $date übernommen';
  }

  @override
  String brewsDepleted(String name) {
    return '„$name“ ist aufgebraucht (Bestand ≤ 0 g).';
  }

  @override
  String get brewsMoveToArchive => 'Ins Archiv';

  @override
  String brewsSavedDeducted(String dose) {
    return 'Brühung gespeichert – $dose vom Bestand abgezogen';
  }

  @override
  String get brewsChangesSaved => 'Änderungen gespeichert';

  @override
  String get brewsSectionCoffeeRecipe => 'Kaffee & Rezept';

  @override
  String get brewsCoffeeRequired => 'Kaffee *';

  @override
  String get brewsSelectCoffee => 'Bitte eine Sorte wählen';

  @override
  String get brewsTakeLast => 'Letzte Parameter dieser Sorte übernehmen';

  @override
  String get brewsRecipeOptional => 'Rezept (optional)';

  @override
  String get brewsDateTime => 'Zeitpunkt';

  @override
  String get brewsMethod => 'Methode';

  @override
  String get brewsYield => 'Ertrag';

  @override
  String brewsRatioValue(String ratio) {
    return 'Ratio: $ratio';
  }

  @override
  String brewsOverdraw(String available) {
    return 'Nur noch $available im Bestand – es werden höchstens $available abgezogen.';
  }

  @override
  String get brewsWaterTemp => 'Wassertemperatur';

  @override
  String get brewsBrewTime => 'Brühzeit';

  @override
  String get brewsBrewTimeHint => 'm:ss, z. B. 2:45';

  @override
  String get brewsBrewTimeFormat => 'Format m:ss';

  @override
  String get brewsGrinder => 'Mühle';

  @override
  String get brewsGrindHint => 'z. B. 22 Klicks';

  @override
  String get brewsSectionRating => 'Bewertung & Sensorik';

  @override
  String get brewsNotesHint =>
      'Geschmackseindrücke, Anpassungen für das nächste Mal…';

  @override
  String get brewsSaveBrew => 'Brühung speichern';

  @override
  String get brewsNotRated => 'nicht bewertet';

  @override
  String get brewsBag => 'Packung';

  @override
  String get brewsBagAuto => 'Automatisch (offene, älteste zuerst)';

  @override
  String brewsBagRoasted(String date) {
    return 'geröstet $date';
  }

  @override
  String get brewsSearchHint => 'Notizen, Kaffee, Rezept oder Mühle suchen…';

  @override
  String get brewsClearSearch => 'Suche löschen';

  @override
  String get brewsPeriodAll => 'Alle Zeiten';

  @override
  String brewsPeriodDays(String days) {
    return 'Letzte $days Tage';
  }

  @override
  String get brewsPeriodYear => 'Dieses Jahr';

  @override
  String get brewsPeriodCustom => 'Zeitraum wählen …';

  @override
  String get brewsSectionMeasurements => 'Messwerte (optional)';

  @override
  String get brewsBeverage => 'Getränkemenge';

  @override
  String get brewsBeverageEstimated => 'Getränkemenge geschätzt';

  @override
  String get brewsExtraction => 'Extraktion';

  @override
  String brewsExtractionValue(String value) {
    return 'Extraktion: $value %';
  }

  @override
  String get brewsWaterRecipe => 'Wasser / Wasserrezept';

  @override
  String get brewsWaterRecipeHint => 'z. B. Volvic, Third Wave Water';

  @override
  String get brewsWaterHardness => 'Wasserhärte';

  @override
  String get brewsPressure => 'Druck';

  @override
  String get brewsPreinfusion => 'Preinfusion';

  @override
  String coffeesOpened(String name) {
    return '„$name“ geöffnet';
  }

  @override
  String coffeesArchived(String name) {
    return '„$name“ ins Archiv verschoben';
  }

  @override
  String coffeesReactivated(String name) {
    return '„$name“ wieder aktiv';
  }

  @override
  String coffeesAddedToShopping(String name) {
    return '„$name“ auf die Einkaufsliste gesetzt';
  }

  @override
  String get coffeesShow => 'Anzeigen';

  @override
  String coffeesDeleteTitle(String name) {
    return '„$name“ löschen?';
  }

  @override
  String get coffeesDeleteMessageNone => 'Die Sorte wird endgültig gelöscht.';

  @override
  String coffeesDeleteMessageBrews(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Alle $count zugehörigen Brühungen werden ebenfalls gelöscht und fehlen danach in Brüh-Log, Statistik und Export. Tipp: Aufgebrauchte Packungen besser ins Archiv („Leer“) verschieben – dann bleibt alles erhalten.',
      one: 'Die zugehörige Brühung wird ebenfalls gelöscht und fehlen danach in Brüh-Log, Statistik und Export. Tipp: Aufgebrauchte Packungen besser ins Archiv („Leer“) verschieben – dann bleibt alles erhalten.',
    );
    return '$_temp0';
  }

  @override
  String coffeesDeleted(String name) {
    return '„$name“ gelöscht';
  }

  @override
  String get coffeesFavoriteRemove => 'Favorit entfernen';

  @override
  String get coffeesFavoriteAdd => 'Als Favorit markieren';

  @override
  String coffeesNotes(String notes) {
    return 'Noten: $notes';
  }

  @override
  String get coffeesUsedUp => 'Aufgebraucht';

  @override
  String coffeesGramsLeft(String grams) {
    return '$grams g übrig';
  }

  @override
  String coffeesShelfRemaining(String remaining, String bag) {
    return 'Noch ~$remaining g / $bag g';
  }

  @override
  String get coffeesSealed => 'versiegelt';

  @override
  String get coffeesOpen => 'Öffnen';

  @override
  String coffeesBoughtOn(String date) {
    return 'Gekauft am $date';
  }

  @override
  String get coffeesReorder => 'Nachbestellen';

  @override
  String get coffeesCoffee => 'Kaffee';

  @override
  String get coffeesNotFound => 'Kaffee nicht gefunden';

  @override
  String get coffeesFavorite => 'Favorit';

  @override
  String get coffeesRemaining => 'Restmenge';

  @override
  String coffeesBrewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Brühungen',
      one: '1 Brühung',
    );
    return '$_temp0';
  }

  @override
  String get coffeesOpenBag => 'Packung öffnen';

  @override
  String get coffeesStartAssistant => 'Brüh-Assistent starten';

  @override
  String get coffeesLog => 'Loggen';

  @override
  String get coffeesBuyAgain => 'Nachkaufen';

  @override
  String coffeesStartMethodBrew(String method) {
    return '$method-Brühung starten';
  }

  @override
  String get coffeesOrigin => 'Herkunft';

  @override
  String get coffeesRegion => 'Region';

  @override
  String get coffeesProcess => 'Aufbereitung';

  @override
  String get coffeesAltitude => 'Anbauhöhe';

  @override
  String get coffeesRoastLevel => 'Röstgrad';

  @override
  String get coffeesPrice => 'Preis';

  @override
  String get coffeesRoastDate => 'Röstdatum';

  @override
  String get coffeesLevelHigh => 'Hoch';

  @override
  String get coffeesLevelMedium => 'Mittel';

  @override
  String get coffeesLevelLow => 'Niedrig';

  @override
  String get coffeesSensoryEmpty =>
      'Sensorik-Ø erscheint nach der ersten bewerteten Brühung.';

  @override
  String get coffeesAcidity => 'Säure';

  @override
  String get coffeesSweetness => 'Süße';

  @override
  String get coffeesBody => 'Körper';

  @override
  String get coffeesBitterness => 'Bitterkeit';

  @override
  String get coffeesAroma => 'Aroma';

  @override
  String get coffeesMoreActions => 'Weitere Aktionen';

  @override
  String get coffeesShowBrews => 'Brühungen anzeigen';

  @override
  String get coffeesMarkEmpty => 'Als aufgebraucht markieren';

  @override
  String get coffeesReactivate => 'Wieder aktivieren';

  @override
  String get coffeesFilterAll => 'Alle';

  @override
  String get coffeesFilterActive => 'Aktiv';

  @override
  String get coffeesFilterStock => 'Vorrat';

  @override
  String get coffeesFilterEmpty => 'Leer';

  @override
  String get coffeesFilterFavorites => 'Favoriten';

  @override
  String get coffeesFilterLight => 'Hell';

  @override
  String get coffeesFilterMedium => 'Mittel';

  @override
  String get coffeesFilterDark => 'Dunkel';

  @override
  String get coffeesAdd => 'Kaffee hinzufügen';

  @override
  String get coffeesMyStock => 'Mein Vorrat';

  @override
  String get coffeesListTitle => 'Kaffeeliste';

  @override
  String get coffeesCatalog => 'Katalog';

  @override
  String get coffeesShelf => 'Regal';

  @override
  String coffeesRoasterFilter(String name) {
    return 'Rösterei: $name';
  }

  @override
  String get coffeesEmptyTitle => 'Noch keine Kaffees';

  @override
  String get coffeesEmptyMessage =>
      'Lege deine erste Packung an – aus der Liste importieren oder manuell erfassen.';

  @override
  String get coffeesNoResults => 'Keine Treffer';

  @override
  String get coffeesNoResultsMessage => 'Suchbegriff oder Filter anpassen.';

  @override
  String get coffeesSearchHint => 'Kaffeesorte, Herkunft oder Rösterei suchen…';

  @override
  String get coffeesClearSearch => 'Suche leeren';

  @override
  String get coffeesShelfActive => 'Geöffnet / Aktiv';

  @override
  String get coffeesShelfActiveShort => 'Aktiv';

  @override
  String get coffeesShelfStock => 'Ungeöffnet / Vorrat';

  @override
  String get coffeesShelfStockShort => 'Vorrat';

  @override
  String get coffeesShelfEmpty => 'Aufgebraucht / Archiv';

  @override
  String get coffeesShelfEmptyShort => 'Archiv';

  @override
  String get coffeesNoBags => 'Keine Packungen';

  @override
  String get coffeesEditTitle => 'Kaffee bearbeiten';

  @override
  String get coffeesTabImport => 'Aus Liste importieren';

  @override
  String get coffeesTabManual => 'Ergänzen / Manuell';

  @override
  String coffeesImageLoadFailed(String error) {
    return 'Bild konnte nicht geladen werden: $error';
  }

  @override
  String get coffeesPickFirst =>
      'Bitte zuerst eine Sorte aus der Liste wählen oder manuell erfassen.';

  @override
  String get coffeesChangesSaved => 'Änderungen gespeichert';

  @override
  String coffeesAdded(String name) {
    return '„$name“ hinzugefügt';
  }

  @override
  String get coffeesSectionBasics => 'Stammdaten';

  @override
  String get coffeesNameLabel => 'Name *';

  @override
  String get coffeesNameRequired => 'Bitte einen Namen angeben';

  @override
  String get coffeesRoaster => 'Rösterei';

  @override
  String get coffeesRoasterLinked => 'Mit gespeicherter Rösterei verknüpft';

  @override
  String get coffeesRoasterHelper => 'Tippen für Vorschläge aus „Röstereien“';

  @override
  String get coffeesCountry => 'Herkunftsland';

  @override
  String get coffeesAltitudeHint => 'z. B. 1950m';

  @override
  String get coffeesTastingNotes => 'Geschmacksnoten';

  @override
  String get coffeesSectionPurchase => 'Kauf & Bestand';

  @override
  String get coffeesPurchaseDate => 'Kaufdatum';

  @override
  String get coffeesBagSize => 'Packungsgröße';

  @override
  String get coffeesRemainingCorrection => 'Restmenge (Korrektur)';

  @override
  String get coffeesStatus => 'Status';

  @override
  String get coffeesSectionPhoto => 'Foto';

  @override
  String get coffeesReplacePhoto => 'Foto ersetzen';

  @override
  String get coffeesChoosePhoto => 'Foto auswählen';

  @override
  String get coffeesRemove => 'Entfernen';

  @override
  String get coffeesPhotoHint => 'Wird auf max. 1200 px Breite verkleinert.';

  @override
  String get coffeesImportSearchHint =>
      'Sorte, Land, Region oder Geschmack suchen…';

  @override
  String coffeesImportLocal(int count) {
    return 'Lokale Stammdaten ($count Treffer). Externe API in den Einstellungen konfigurierbar.';
  }

  @override
  String get coffeesImportFallback =>
      'Externe API nicht erreichbar – lokale Liste wird verwendet.';

  @override
  String get coffeesImportExternal => 'Treffer aus externer Kaffee-API';

  @override
  String coffeesImportEmptyMessage(String tab) {
    return 'Im Tab „$tab“ lässt sich jede Sorte frei erfassen.';
  }

  @override
  String get coffeesBags => 'Packungen';

  @override
  String get coffeesBagAdd => 'Packung hinzufügen';

  @override
  String get coffeesBagEdit => 'Packung bearbeiten';

  @override
  String coffeesBagAdded(String name) {
    return 'Packung für „$name“ hinzugefügt';
  }

  @override
  String get coffeesBagDeleteTitle => 'Packung löschen?';

  @override
  String get coffeesBagDeleteMessage =>
      'Die Brühungen aus dieser Packung bleiben im Brüh-Log. Tipp: Aufgebrauchte Packungen als leer markieren, dann zählt der Kaufpreis weiter in der Statistik.';

  @override
  String get coffeesBagDeleted => 'Packung gelöscht';

  @override
  String get coffeesBagsNone => 'Keine Packung vorhanden.';

  @override
  String coffeesBagsShowEmpty(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count leere Packungen anzeigen',
      one: '1 leere Packung anzeigen',
    );
    return '$_temp0';
  }

  @override
  String get coffeesBagsHideEmpty => 'Leere Packungen ausblenden';

  @override
  String get coffeesFreeze => 'Einfrieren';

  @override
  String get coffeesThaw => 'Auftauen';

  @override
  String coffeesFrozen(String name) {
    return '„$name“ eingefroren, das Alter bleibt stehen';
  }

  @override
  String coffeesThawed(String name) {
    return '„$name“ aufgetaut';
  }

  @override
  String get coffeesPeakTitle => 'Trinkfenster';

  @override
  String coffeesPeakWindow(String from, String to) {
    return 'Tag $from–$to';
  }

  @override
  String get coffeesPeakFrom => 'Ab';

  @override
  String get coffeesPeakTo => 'Bis';

  @override
  String get coffeesDaysUnit => 'Tage nach Röstung';

  @override
  String get coffeesPeakHelper => 'Leer lassen für den Standard nach Röstgrad.';

  @override
  String get coffeesPeakInvalid => '1 bis 730 Tage';

  @override
  String get coffeesPeakOrder => 'Muss nach dem Anfang liegen';

  @override
  String get coffeesAdjustTitle => 'Bestand ändern';

  @override
  String coffeesAdjustCurrent(String name, String amount) {
    return '$name: noch $amount';
  }

  @override
  String get coffeesAdjustAmount => 'Entnommen';

  @override
  String get coffeesAdjustNewRemaining => 'Tatsächlicher Rest';

  @override
  String get coffeesAdjustNote => 'Notiz (optional)';

  @override
  String coffeesAdjustDone(String amount) {
    return 'Bestand geändert, noch $amount';
  }

  @override
  String get coffeesAdjustUndo => 'Rückgängig machen';

  @override
  String get coffeesAdjustUndone => 'Änderung rückgängig gemacht';

  @override
  String get coffeesAdjustments => 'Bestandsänderungen';

  @override
  String coffeesAdjustShowAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Alle $count anzeigen',
    );
    return '$_temp0';
  }

  @override
  String get coffeesReasonDialIn => 'Mühle eingestellt';

  @override
  String get coffeesReasonSpilled => 'Verschüttet';

  @override
  String get coffeesReasonGifted => 'Verschenkt';

  @override
  String get coffeesReasonCorrection => 'Korrektur';

  @override
  String get coffeesReasonOther => 'Sonstiges';

  @override
  String coffeesSortBy(String sort) {
    return 'Sortierung: $sort';
  }

  @override
  String get coffeesSortStandard => 'Status und Favoriten';

  @override
  String get coffeesSortName => 'Name';

  @override
  String get coffeesSortRoastNewest => 'Frischeste Röstung zuerst';

  @override
  String get coffeesSortRoastOldest => 'Älteste Röstung zuerst';

  @override
  String get coffeesSortRating => 'Beste Bewertung zuerst';

  @override
  String get coffeesSortRemaining => 'Größter Rest zuerst';

  @override
  String get coffeesSortLastBrewed => 'Zuletzt gebrüht';

  @override
  String get appTitle => 'BrewList';

  @override
  String get commonSave => 'Speichern';

  @override
  String get commonSaving => 'Speichert…';

  @override
  String get commonCancel => 'Abbrechen';

  @override
  String get commonDelete => 'Löschen';

  @override
  String get commonEdit => 'Bearbeiten';

  @override
  String get commonClose => 'Schließen';

  @override
  String get commonAdd => 'Hinzufügen';

  @override
  String get commonSearch => 'Suchen';

  @override
  String get commonRetry => 'Erneut versuchen';

  @override
  String get commonYes => 'ja';

  @override
  String get commonNo => 'nein';

  @override
  String get commonNone => '–';

  @override
  String commonError(String error) {
    return 'Fehler: $error';
  }

  @override
  String commonSaveFailed(String error) {
    return 'Speichern fehlgeschlagen: $error';
  }

  @override
  String get coreNavCoffees => 'Kaffeeliste';

  @override
  String get coreNavCoffeesShort => 'Kaffee';

  @override
  String get coreNavTimer => 'Brüh-Timer';

  @override
  String get coreNavTimerShort => 'Timer';

  @override
  String get coreNavLog => 'Brüh-Log';

  @override
  String get coreNavLogShort => 'Log';

  @override
  String get coreNavRecipes => 'Rezepte';

  @override
  String get coreNavRoasters => 'Röstereien';

  @override
  String get coreNavInsights => 'Einblicke';

  @override
  String get coreNavSettings => 'Einstellungen';

  @override
  String get coreFreshnessUnknown => 'Röstdatum unbekannt';

  @override
  String coreFreshnessFuture(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Röstung in $count Tagen',
      one: 'Röstung in 1 Tag',
    );
    return '$_temp0';
  }

  @override
  String get coreFreshnessToday => 'Heute geröstet';

  @override
  String coreFreshnessDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Geröstet vor $count Tagen',
      one: 'Geröstet vor 1 Tag',
    );
    return '$_temp0';
  }

  @override
  String coreStageOver(String days) {
    return 'Über $days Tage';
  }

  @override
  String get coreStageFrozen => 'Eingefroren';

  @override
  String coreStageResting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ruht noch $count Tage',
      one: 'Ruht noch 1 Tag',
    );
    return '$_temp0';
  }

  @override
  String coreStagePeak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Trinkfenster: noch $count Tage',
      one: 'Trinkfenster: noch 1 Tag',
      zero: 'Trinkfenster endet heute',
    );
    return '$_temp0';
  }

  @override
  String get coreStageFading => 'Trinkfenster vorbei';

  @override
  String get dataMethodVollautomat => 'Vollautomat';

  @override
  String get dataMethodOther => 'Andere';

  @override
  String get dataProcessWashed => 'Gewaschen';

  @override
  String get dataProcessNatural => 'Natural';

  @override
  String get dataProcessHoney => 'Honey';

  @override
  String get dataProcessAnaerobic => 'Anaerob';

  @override
  String get dataProcessOther => 'Andere';

  @override
  String get dataRoastLight => 'Hell';

  @override
  String get dataRoastMedium => 'Mittel';

  @override
  String get dataRoastDark => 'Dunkel';

  @override
  String get dataRoastOmni => 'Omni';

  @override
  String get dataRoastLightLong => 'Helle Röstung';

  @override
  String get dataRoastMediumLong => 'Mittlere Röstung';

  @override
  String get dataRoastDarkLong => 'Dunkle Röstung';

  @override
  String get dataRoastOmniLong => 'Omni-Röstung';

  @override
  String get dataStatusActive => 'Geöffnet';

  @override
  String get dataStatusStock => 'Vorrat';

  @override
  String get dataStatusEmpty => 'Aufgebraucht';

  @override
  String get dataCsvDate => 'Datum';

  @override
  String get dataCsvCoffee => 'Kaffee';

  @override
  String get dataCsvRoaster => 'Rösterei';

  @override
  String get dataCsvMethod => 'Methode';

  @override
  String get dataCsvRecipe => 'Rezept';

  @override
  String get dataCsvDose => 'Dosis (g)';

  @override
  String get dataCsvWater => 'Wasser (g)';

  @override
  String get dataCsvRatio => 'Ratio';

  @override
  String get dataCsvTemp => 'Temperatur (°C)';

  @override
  String get dataCsvGrinder => 'Mühle';

  @override
  String get dataCsvGrindSetting => 'Mahlgrad';

  @override
  String get dataCsvBrewTime => 'Brühzeit (s)';

  @override
  String get dataCsvRating => 'Bewertung';

  @override
  String get dataCsvAcidity => 'Säure';

  @override
  String get dataCsvSweetness => 'Süße';

  @override
  String get dataCsvBody => 'Körper';

  @override
  String get dataCsvBitterness => 'Bitterkeit';

  @override
  String get dataCsvAroma => 'Aroma';

  @override
  String get dataCsvNotes => 'Notizen';

  @override
  String get dataCsvName => 'Name';

  @override
  String get dataCsvCountry => 'Land';

  @override
  String get dataCsvRegion => 'Region';

  @override
  String get dataCsvAltitude => 'Höhe';

  @override
  String get dataCsvProcess => 'Aufbereitung';

  @override
  String get dataCsvRoastLevel => 'Röstgrad';

  @override
  String get dataCsvTastingNotes => 'Geschmacksnoten';

  @override
  String get dataCsvPurchaseDate => 'Kaufdatum';

  @override
  String get dataCsvRoastDate => 'Röstdatum';

  @override
  String get dataCsvBagSize => 'Packung (g)';

  @override
  String get dataCsvRemaining => 'Rest (g)';

  @override
  String get dataCsvPrice => 'Preis (€)';

  @override
  String get dataCsvStatus => 'Status';

  @override
  String get dataCsvFavorite => 'Favorit';

  @override
  String get dataScaleNoneSelected => 'Keine Waage ausgewählt.';

  @override
  String get dataScaleNeedsHttps =>
      'Web Bluetooth benötigt HTTPS oder localhost.';

  @override
  String dataScaleConnectFailed(String error) {
    return 'Verbindung fehlgeschlagen: $error';
  }

  @override
  String get dataScaleUnsupported => 'Web Bluetooth nicht verfügbar';

  @override
  String get dataScaleNoProtocol =>
      'Waage verbunden, aber kein unterstütztes Protokoll gefunden.';

  @override
  String dataLocationUnavailable(String error) {
    return 'Standort nicht verfügbar: $error';
  }

  @override
  String get dataLocationNoAccess => 'Kein Standortzugriff';

  @override
  String get dataLocationNotSupported => 'Geolocation nicht verfügbar';

  @override
  String get dataLocationDenied => 'abgelehnt';

  @override
  String get dataCsvExtraction => 'Extraktion (%)';

  @override
  String get dataCsvBeverage => 'Getränk (g)';

  @override
  String get dataCsvWaterRecipe => 'Wasser';

  @override
  String get dataCsvHardness => 'Wasserhärte (°dH)';

  @override
  String get dataCsvPressure => 'Druck (bar)';

  @override
  String get dataCsvPreinfusion => 'Preinfusion (s)';

  @override
  String get equipmentTitle => 'Geräte & Wartung';

  @override
  String get equipmentManage => 'Geräte & Wartung verwalten';

  @override
  String get equipmentAdd => 'Gerät hinzufügen';

  @override
  String get equipmentEmpty => 'Noch keine Geräte';

  @override
  String get equipmentEmptyMessage =>
      'Lege Mühle, Brüher oder Kessel an, um sie bei Brühungen auszuwählen und an die Wartung erinnert zu werden.';

  @override
  String get equipmentType => 'Art';

  @override
  String get equipmentName => 'Name';

  @override
  String get equipmentNameRequired => 'Bitte einen Namen eingeben';

  @override
  String get equipmentNotes => 'Notizen';

  @override
  String get equipmentTypeGrinder => 'Mühle';

  @override
  String get equipmentTypeBrewer => 'Brüher';

  @override
  String get equipmentTypeMachine => 'Espressomaschine';

  @override
  String get equipmentTypeKettle => 'Wasserkocher';

  @override
  String get equipmentTypeScale => 'Waage';

  @override
  String get equipmentTypeFilter => 'Filter';

  @override
  String get equipmentTypeOther => 'Sonstiges';

  @override
  String get equipmentTaskClean => 'Reinigen';

  @override
  String get equipmentTaskBackflush => 'Rückspülen';

  @override
  String get equipmentTaskDescale => 'Entkalken';

  @override
  String get equipmentSuggestTasks => 'Wartungserinnerungen anlegen';

  @override
  String equipmentEveryDays(String task, String days) {
    return '$task alle $days Tage';
  }

  @override
  String equipmentUses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Brühungen',
      one: '1 Brühung',
      zero: 'noch nicht benutzt',
    );
    return '$_temp0';
  }

  @override
  String equipmentDeleteTitle(String name) {
    return '„$name“ löschen?';
  }

  @override
  String get equipmentDeleteMessage =>
      'Auch die Wartungserinnerungen werden gelöscht. Brühungen bleiben erhalten.';

  @override
  String get equipmentDeleted => 'Gerät gelöscht';

  @override
  String get equipmentTaskAdd => 'Erinnerung hinzufügen';

  @override
  String get equipmentTaskTitle => 'Aufgabe';

  @override
  String get equipmentTaskMenu => 'Weitere Aktionen';

  @override
  String get equipmentIntervalDays => 'Alle … Tage';

  @override
  String get equipmentIntervalBrews => 'Alle … Brühungen';

  @override
  String get equipmentIntervalHelper =>
      'Eines von beiden reicht. Sind beide gesetzt, zählt, was zuerst erreicht ist.';

  @override
  String get equipmentIntervalInvalid => 'Bitte eine ganze Zahl eingeben';

  @override
  String get equipmentIntervalRequired => 'Tage oder Brühungen angeben';

  @override
  String get equipmentMarkDone => 'Erledigt';

  @override
  String equipmentTaskDone(String task) {
    return '„$task“ erledigt, das Intervall beginnt neu';
  }

  @override
  String equipmentLastDone(String date) {
    return 'zuletzt $date';
  }

  @override
  String get equipmentDue => 'Jetzt fällig';

  @override
  String equipmentDueInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'in $count Tagen',
      one: 'in 1 Tag',
    );
    return '$_temp0';
  }

  @override
  String equipmentDueInBrews(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'nach $count Brühungen',
      one: 'nach 1 Brühung',
    );
    return '$_temp0';
  }

  @override
  String equipmentHint(String items) {
    return 'Wartung fällig: $items';
  }

  @override
  String get equipmentUsed => 'Verwendete Geräte';

  @override
  String get insightsPeriodWeek => '7 Tage';

  @override
  String get insightsPeriodMonth => '30 Tage';

  @override
  String get insightsPeriodYear => '1 Jahr';

  @override
  String get insightsPeriodAll => 'Gesamt';

  @override
  String get insightsUnknown => 'Unbekannt';

  @override
  String get insightsMonthsShort =>
      'Jan,Feb,Mär,Apr,Mai,Jun,Jul,Aug,Sep,Okt,Nov,Dez';

  @override
  String insightsDayLabel(String day, String month) {
    return '$day.$month.';
  }

  @override
  String get insightsTitle => 'Einblicke';

  @override
  String get insightsEmptyTitle => 'Noch keine Daten';

  @override
  String get insightsEmptyMessage =>
      'Statistiken erscheinen, sobald Brühungen geloggt sind.';

  @override
  String get insightsKpiBrews => 'Brühungen';

  @override
  String insightsKpiBrewsSub(String avg) {
    return 'Ø $avg / Tag';
  }

  @override
  String get insightsKpiConsumption => 'Verbrauch';

  @override
  String insightsKpiConsumptionSub(String grams) {
    return '$grams g / Tasse';
  }

  @override
  String get insightsKpiCost => 'Kaffeekosten';

  @override
  String insightsKpiCostSub(String avg, String spend) {
    return 'Ø $avg / Tasse · Käufe $spend';
  }

  @override
  String get insightsKpiTopMethod => 'Top-Methode';

  @override
  String insightsKpiTopMethodSub(String percent, String rating) {
    return '$percent % · Ø $rating ★';
  }

  @override
  String insightsKpiTopMethodSubNone(String rating) {
    return 'Ø $rating ★';
  }

  @override
  String get insightsChartHistory => 'Verlauf';

  @override
  String get insightsMetricCups => 'Tassen';

  @override
  String get insightsMetricGrams => 'Gramm';

  @override
  String get insightsMetricRating => 'Ø ★';

  @override
  String insightsTooltipCups(String value) {
    return '$value Tassen';
  }

  @override
  String get insightsChartOrigins => 'Herkunftsländer';

  @override
  String get insightsChartMethods => 'Zubereitungsarten';

  @override
  String get insightsChartAromas => 'Aromen-Tag-Cloud';

  @override
  String get insightsChartTopCoffees => 'Top-Sorten';

  @override
  String get insightsChartSweetSpot => 'Sweet-Spot';

  @override
  String get insightsSweetSpotEmpty =>
      'Bewerte Brühungen, um die besten Parameter je Sorte zu sehen.';

  @override
  String get insightsSweetSpotCoffee => 'Sorte';

  @override
  String insightsSweetSpotBasedOn(int count, String rating) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Basierend auf den $count bestbewerteten Brühungen (Ø $rating ★)',
      one: 'Basierend auf der bestbewerteten Brühung (Ø $rating ★)',
    );
    return '$_temp0';
  }

  @override
  String get insightsSweetSpotTemp => 'Temperatur';

  @override
  String get insightsSweetSpotRatio => 'Ratio';

  @override
  String get insightsSweetSpotGrind => 'Mahlgrad';

  @override
  String get insightsSweetSpotMethod => 'Methode';

  @override
  String insightsSweetSpotGrinder(String grinder) {
    return 'Mühle: $grinder';
  }

  @override
  String get insightsNoData => 'Keine Daten';

  @override
  String get insightsOther => 'Sonstige';

  @override
  String get insightsAromasEmpty =>
      'Noch keine Geschmacksnoten bei den gebrühten Kaffees hinterlegt.';

  @override
  String insightsBrewedTimes(int count) {
    return '$count× gebrüht';
  }

  @override
  String get insightsRankingEmpty =>
      'Noch keine bewerteten Brühungen im Zeitraum.';

  @override
  String insightsRatedBrews(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bewertete Brühungen',
      one: '1 bewertete Brühung',
    );
    return '$_temp0';
  }

  @override
  String get loginPassword => 'Passwort';

  @override
  String get loginSubmit => 'Anmelden';

  @override
  String get loginLogout => 'Abmelden';

  @override
  String get loginWrongPassword => 'Das Passwort stimmt nicht.';

  @override
  String get loginTooManyAttempts =>
      'Zu viele Versuche. Bitte warte eine Minute.';

  @override
  String get loginFailed => 'Der Server ist nicht erreichbar.';

  @override
  String get loginShowPassword => 'Passwort anzeigen';

  @override
  String get loginHidePassword => 'Passwort verbergen';

  @override
  String get recipesTitle => 'Rechner & Rezepte';

  @override
  String get recipesNewCustom => 'Eigenes Rezept';

  @override
  String get recipesNewShort => 'Neu';

  @override
  String get recipesLibrary => 'Rezept-Bibliothek';

  @override
  String get recipesCalculator => 'Brüh-Rechner';

  @override
  String get recipesFilter => 'Filter';

  @override
  String get recipesEspresso => 'Espresso';

  @override
  String get recipesCoffeeAmount => 'Kaffeemenge';

  @override
  String get recipesBrewRatio => 'Brühverhältnis';

  @override
  String get recipesYield => 'Ertrag';

  @override
  String get recipesWater => 'Wasser';

  @override
  String get recipesCoffee => 'Kaffee';

  @override
  String get recipesBloomWater => 'Bloom-Wasser';

  @override
  String get recipesBloomHint => '3 × Dosis';

  @override
  String get recipesScaleRecipe => 'Rezept skalieren';

  @override
  String get recipesFreeMode => 'Freier Modus';

  @override
  String get recipesBrewWithValues => 'Mit diesen Werten brühen';

  @override
  String get recipesBrew => 'Brühen';

  @override
  String get recipesEmptyTitle => 'Keine Rezepte';

  @override
  String get recipesEmptyMessage =>
      'Preset-Rezepte lassen sich in den Einstellungen wiederherstellen.';

  @override
  String recipesDeleteConfirm(String name) {
    return '„$name“ löschen?';
  }

  @override
  String get recipesDeleted => 'Rezept gelöscht';

  @override
  String get recipesAuthorOwn => 'Eigene';

  @override
  String get recipesPreset => 'Preset';

  @override
  String get recipesActions => 'Aktionen';

  @override
  String get recipesDuplicate => 'Duplizieren & anpassen';

  @override
  String recipesPhaseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Phasen',
      one: '1 Phase',
    );
    return '$_temp0';
  }

  @override
  String recipesCopyName(String name) {
    return '$name (Kopie)';
  }

  @override
  String recipesDefaultPhaseTitle(String step) {
    return 'Phase $step';
  }

  @override
  String get recipesDefaultBloomTitle => 'Blooming';

  @override
  String get recipesDefaultBloomHint => 'Gleichmäßig benetzen';

  @override
  String get recipesDefaultPourTitle => 'Aufguss';

  @override
  String get recipesDefaultPourHint => 'Kreisend aufgießen';

  @override
  String get recipesDefaultDrawdownTitle => 'Drawdown';

  @override
  String get recipesDefaultDrawdownHint => 'Abtropfen lassen';

  @override
  String recipesSaved(String name) {
    return 'Rezept „$name“ gespeichert';
  }

  @override
  String get recipesEditTitle => 'Rezept bearbeiten';

  @override
  String get recipesNewTitle => 'Neues Rezept';

  @override
  String get recipesSectionGeneral => 'Allgemein';

  @override
  String get recipesNameLabel => 'Name *';

  @override
  String get recipesNameRequired => 'Bitte einen Namen angeben';

  @override
  String get recipesAuthor => 'Autor';

  @override
  String get recipesMethod => 'Methode';

  @override
  String get recipesDose => 'Dosis';

  @override
  String get recipesRatioLabel => 'Ratio 1:';

  @override
  String get recipesTemp => 'Temp.';

  @override
  String get recipesDescription => 'Beschreibung';

  @override
  String get recipesPhases => 'Phasen';

  @override
  String recipesScaleWater(String target) {
    return 'Wassermengen auf $target g skalieren';
  }

  @override
  String get recipesPhaseTitle => 'Titel';

  @override
  String get recipesMoveUp => 'Nach oben';

  @override
  String get recipesMoveDown => 'Nach unten';

  @override
  String get recipesRemovePhase => 'Phase entfernen';

  @override
  String get recipesWaterAdd => '+ Wasser';

  @override
  String get recipesDuration => 'Dauer';

  @override
  String get recipesPourHint => 'Gieß-Hinweis';

  @override
  String get recipesAddPhase => 'Phase hinzufügen';

  @override
  String get shareAction => 'Teilen';

  @override
  String shareTitle(String name) {
    return '„$name“ teilen';
  }

  @override
  String get shareQr => 'QR-Code mit dem Rezept';

  @override
  String get shareQrTooLong =>
      'Für einen QR-Code ist das Rezept zu lang. Der Link funktioniert trotzdem.';

  @override
  String get shareCopyLink => 'Link kopieren';

  @override
  String get shareLinkCopied => 'Link kopiert';

  @override
  String get shareLinkHint =>
      'Das Rezept steckt im Link. In einer anderen BrewList lässt er sich unter „Rezepte importieren“ einfügen.';

  @override
  String get shareSchema => 'Rezept-Apps (schema.org)';

  @override
  String get shareSchemaHint =>
      'JSON für Mealie, Nextcloud Cookbook, Tandoor und andere';

  @override
  String get shareTandoor => 'Tandoor-Export';

  @override
  String get shareTandoorHint => 'ZIP für den Datei-Import von Tandoor';

  @override
  String get shareBrewList => 'BrewList-Datei';

  @override
  String get shareBrewListHint => 'Zum Aufheben oder für eine andere BrewList';

  @override
  String get importTitle => 'Rezepte importieren';

  @override
  String get importHint =>
      'Aus BrewList, Tandoor, Mealie, Nextcloud Cookbook oder dem Quelltext einer Rezeptseite.';

  @override
  String get importPaste => 'BrewList-Link, JSON oder HTML einfügen';

  @override
  String get importChooseFile => 'Datei wählen (JSON, HTML, ZIP)';

  @override
  String get importPreview => 'Vorschau';

  @override
  String importSave(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Rezepte übernehmen',
      one: 'Rezept übernehmen',
    );
    return '$_temp0';
  }

  @override
  String importDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Rezepte übernommen',
      one: 'Rezept übernommen',
    );
    return '$_temp0';
  }

  @override
  String get importNothingFound => 'Darin wurde kein lesbares Rezept gefunden.';

  @override
  String get importWarnDose => 'Keine Kaffeemenge gefunden, 15 g angenommen';

  @override
  String get importWarnWater => 'Keine Wassermenge gefunden';

  @override
  String get importWarnTimes => 'Schritte ohne Zeitangabe haben 30 s bekommen';

  @override
  String get importWarnMethod => 'Methode nicht erkannt';

  @override
  String get roastersAdd => 'Rösterei hinzufügen';

  @override
  String get roastersTitle => 'Röstereien & Herkunft';

  @override
  String get roastersRoaster => 'Rösterei';

  @override
  String get roastersSelectPrompt => 'Rösterei wählen';

  @override
  String get roastersTabMap => 'Karte';

  @override
  String get roastersTabList => 'Liste';

  @override
  String get roastersSearchHint => 'Rösterei oder Stadt suchen…';

  @override
  String get roastersShowDistance => 'Entfernung anzeigen';

  @override
  String get roastersEmpty => 'Keine Röstereien';

  @override
  String get roastersNotFound => 'Rösterei nicht gefunden';

  @override
  String roastersDeleteConfirmTitle(String name) {
    return '„$name“ löschen?';
  }

  @override
  String get roastersDeleteConfirmMessage =>
      'Verknüpfte Kaffees bleiben erhalten.';

  @override
  String get roastersDeleted => 'Rösterei gelöscht';

  @override
  String get roastersLocationUnknown => 'Ort unbekannt';

  @override
  String get roastersPhilosophy => 'Philosophie';

  @override
  String roastersMyCoffees(String count) {
    return 'Meine Kaffees ($count)';
  }

  @override
  String get roastersNoCoffees => 'Noch keine Kaffees dieser Rösterei.';

  @override
  String get roastersFilterBeans => 'Bohnen dieser Rösterei filtern';

  @override
  String get roastersEditTitle => 'Rösterei bearbeiten';

  @override
  String roastersSaved(String name) {
    return 'Rösterei „$name“ gespeichert';
  }

  @override
  String get roastersNameLabel => 'Name *';

  @override
  String get roastersNameRequired => 'Bitte einen Namen angeben';

  @override
  String get roastersCity => 'Stadt';

  @override
  String get roastersCountry => 'Land';

  @override
  String get roastersFocus => 'Fokus';

  @override
  String get roastersFocusHint => 'z. B. Spezialisiert auf helle Röstungen';

  @override
  String get roastersWebsite => 'Website';

  @override
  String get roastersSectionLocation => 'Standort';

  @override
  String get roastersMapHint =>
      'Auf die Karte tippen, um die Koordinaten zu setzen.';

  @override
  String get roastersLatitude => 'Breitengrad';

  @override
  String get roastersLongitude => 'Längengrad';

  @override
  String get roastersSectionPhoto => 'Foto';

  @override
  String get roastersPickPhoto => 'Foto auswählen';

  @override
  String get roastersReplacePhoto => 'Foto ersetzen';

  @override
  String get roastersMapAttribution => '© OpenStreetMap-Mitwirkende';

  @override
  String get roastersZoomIn => 'Vergrößern';

  @override
  String get roastersZoomOut => 'Verkleinern';

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get settingsShoppingTitle => 'Einkaufsliste';

  @override
  String get settingsShoppingSubtitle => 'Zum Nachbestellen markierte Kaffees';

  @override
  String get settingsShoppingAddTitle => 'Zur Einkaufsliste';

  @override
  String get settingsShoppingCoffeeLabel => 'Kaffee *';

  @override
  String get settingsShoppingRoasterLabel => 'Rösterei';

  @override
  String get settingsShoppingBagSizeLabel => 'Packungsgröße';

  @override
  String settingsToStockTitle(String name) {
    return '„$name“ in den Vorrat';
  }

  @override
  String settingsToStockMessage(String grams) {
    return 'Neue Packung mit $grams g als „Vorrat“ anlegen.';
  }

  @override
  String get settingsToStockPriceLabel => 'Preis (optional)';

  @override
  String get settingsToStockConfirm => 'Übernehmen';

  @override
  String settingsToStockDone(String name) {
    return '„$name“ als Vorrat angelegt';
  }

  @override
  String get settingsShoppingEmpty =>
      'Die Einkaufsliste ist leer. Aufgebrauchte Packungen lassen sich im Regal mit „Nachbestellen“ hinzufügen.';

  @override
  String get settingsShoppingToStockTooltip => 'Als neuen Bestand übernehmen';

  @override
  String get settingsShoppingAddButton => 'Eintrag hinzufügen';

  @override
  String get settingsEquipmentTitle => 'Equipment & Quellen';

  @override
  String get settingsEquipmentSubtitle =>
      'Standardwerte für neue Brühungen, gelten auf allen Geräten';

  @override
  String get settingsSaved => 'Einstellungen gespeichert';

  @override
  String get settingsDefaultGrinder => 'Standard-Mühle';

  @override
  String get settingsDefaultGrinderHint => 'z. B. Comandante C40';

  @override
  String get settingsDefaultMethod => 'Standard-Methode';

  @override
  String get settingsDose => 'Dosis';

  @override
  String get settingsRatio => 'Ratio 1:';

  @override
  String get settingsTemp => 'Temp.';

  @override
  String get settingsDataSources => 'Datenquellen';

  @override
  String get settingsServerUrl => 'PocketBase-URL';

  @override
  String settingsServerUrlHint(String origin) {
    return 'leer = $origin';
  }

  @override
  String get settingsServerUrlHelper =>
      'Gilt nur für dieses Gerät. Leer lassen, wenn die App über Nginx ausgeliefert wird.';

  @override
  String get settingsExternalApi => 'Externe Kaffee-API (optional)';

  @override
  String settingsExternalApiHint(String q) {
    return 'https://…/coffees?search=$q';
  }

  @override
  String settingsExternalApiHelper(String q) {
    return '$q = Suchbegriff. Ohne URL wird die lokale Liste genutzt.';
  }

  @override
  String get settingsTiles => 'Karten-Kacheln';

  @override
  String get settingsTilesHelper => 'Standard: OpenStreetMap';

  @override
  String get settingsLanguageTitle => 'Sprache / Language';

  @override
  String get settingsLanguageSubtitle =>
      'Sprache und Darstellung der Oberfläche';

  @override
  String get settingsLanguageLabel => 'Sprache';

  @override
  String settingsLanguageSystem(String language) {
    return 'System ($language)';
  }

  @override
  String get settingsExportTitle => 'Daten-Export';

  @override
  String get settingsExportSubtitle => 'Backup und Tabellen für Excel/Calc';

  @override
  String get settingsExportFileBrews => 'bruehungen';

  @override
  String get settingsExportFileCoffees => 'kaffees';

  @override
  String settingsExportFailed(String error) {
    return 'Export fehlgeschlagen: $error';
  }

  @override
  String get settingsPresetsComplete => 'Alle Preset-Rezepte sind vorhanden';

  @override
  String settingsPresetsRestored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Preset-Rezepte wiederhergestellt',
      one: '1 Preset-Rezept wiederhergestellt',
    );
    return '$_temp0';
  }

  @override
  String get settingsDemoConfirmTitle => 'Demo-Daten laden?';

  @override
  String get settingsDemoConfirmMessage =>
      'Legt 6 Beispiel-Kaffees und 40 Brühungen an. Sie lassen sich danach einzeln löschen.';

  @override
  String get settingsDemoConfirmOk => 'Laden';

  @override
  String get settingsDemoLoading => 'Demo-Daten werden angelegt…';

  @override
  String get settingsDemoDone => 'Demo-Daten angelegt';

  @override
  String get settingsExportBrews => 'Brühungen (.csv)';

  @override
  String get settingsExportCoffees => 'Kaffees (.csv)';

  @override
  String get settingsExportCsvHint =>
      'CSV: UTF-8 mit BOM, Semikolon und Dezimalkomma – öffnet direkt in Excel.';

  @override
  String get settingsRestorePresets => 'Preset-Rezepte wiederherstellen';

  @override
  String get settingsLoadDemo => 'Demo-Daten laden';

  @override
  String get settingsSystemTitle => 'System-Status';

  @override
  String get settingsConnected => 'Verbunden';

  @override
  String get settingsUnreachable => 'Nicht erreichbar';

  @override
  String get settingsStatusError => 'Fehler';

  @override
  String get settingsBluetooth => 'Web Bluetooth (Waage)';

  @override
  String get settingsAvailable => 'Verfügbar';

  @override
  String get settingsUnavailable => 'Nicht verfügbar';

  @override
  String get settingsAppVersion => 'App-Version';

  @override
  String get settingsCheckAgain => 'Erneut prüfen';

  @override
  String get settingsAppearanceLabel => 'Darstellung';

  @override
  String get settingsAppearanceSystem => 'System';

  @override
  String get settingsAppearanceLight => 'Hell';

  @override
  String get settingsAppearanceDark => 'Dunkel';

  @override
  String settingsAppearanceSystemHint(String mode) {
    return 'Folgt der Einstellung des Geräts (aktuell: $mode).';
  }

  @override
  String get settingsBackupCreate => 'Backup herunterladen (mit Fotos)';

  @override
  String get settingsBackupCreating => 'Backup wird erstellt …';

  @override
  String settingsBackupCreated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Backup mit $count Fotos erstellt',
      one: 'Backup mit 1 Foto erstellt',
      zero: 'Backup erstellt',
    );
    return '$_temp0';
  }

  @override
  String get settingsRestore => 'Backup einspielen';

  @override
  String get settingsRestoreTitle => 'Backup einspielen?';

  @override
  String settingsRestoreContent(
    String date,
    String coffees,
    String brews,
    String recipes,
    String photos,
  ) {
    return 'Backup vom $date: $coffees Sorten, $brews Brühungen, $recipes Rezepte, $photos Fotos.';
  }

  @override
  String get settingsRestoreMerge => 'Zusammenführen';

  @override
  String get settingsRestoreMergeHint =>
      'Gleiche Einträge werden überschrieben, neuere bleiben erhalten.';

  @override
  String get settingsRestoreReplace => 'Alles ersetzen';

  @override
  String get settingsRestoreReplaceHint =>
      'Löscht alles, was nicht im Backup steht.';

  @override
  String get settingsRestoreConfirm => 'Einspielen';

  @override
  String get settingsRestoreRunning => 'Backup wird eingespielt …';

  @override
  String settingsRestoreDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge eingespielt',
      one: '1 Eintrag eingespielt',
    );
    return '$_temp0';
  }

  @override
  String settingsRestoreImagesFailed(String count, String failed) {
    return '$count Einträge eingespielt, $failed Fotos konnten nicht hochgeladen werden.';
  }

  @override
  String settingsRestoreFailed(String error) {
    return 'Einspielen fehlgeschlagen, es wurde nichts geändert: $error';
  }

  @override
  String get settingsRestoreInvalid => 'Das ist kein BrewList-Backup.';

  @override
  String get settingsSavedLocally =>
      'Nur auf diesem Gerät gespeichert, der Server ist nicht erreichbar.';

  @override
  String sharedStarsHalf(String value) {
    return '$value Sterne';
  }

  @override
  String sharedStars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Sterne',
      one: '1 Stern',
    );
    return '$_temp0';
  }

  @override
  String sharedFreshnessTooltip(String days) {
    return 'Röstdatum liegt mehr als $days Tage zurück';
  }

  @override
  String sharedFreshnessBadge(String days) {
    return '> $days Tage';
  }

  @override
  String get sharedNoConnectionTitle => 'Keine Verbindung zum Server';

  @override
  String sharedNoConnectionMessage(String url) {
    return 'PocketBase unter $url ist nicht erreichbar. Läuft der Backend-Container? Die Server-URL lässt sich in den Einstellungen anpassen.';
  }

  @override
  String get sharedRequired => 'Pflichtfeld';

  @override
  String get sharedInvalidNumber => 'Ungültige Zahl';

  @override
  String sharedMin(String value) {
    return 'Mindestens $value';
  }

  @override
  String sharedMax(String value) {
    return 'Höchstens $value';
  }

  @override
  String get sharedDatePickerHelp => 'Datum';

  @override
  String get sharedClear => 'Leeren';

  @override
  String get sharedTagHint => 'Note eingeben und Enter drücken';

  @override
  String get sharedNavMore => 'Mehr';

  @override
  String get timerTitle => 'Brüh-Assistent';

  @override
  String get timerSubtitle => 'Rezept wählen, Timer starten, Phasen folgen.';

  @override
  String get timerSteps => 'Phasen';

  @override
  String get timerStepGuide => 'Phasen-Leitfaden';

  @override
  String get timerFreeModeHint =>
      'Freier Modus: Der Timer zählt hoch, ohne Phasen-Vorgaben.';

  @override
  String get timerStatusRunning => 'Läuft';

  @override
  String get timerStatusPaused => 'Pausiert';

  @override
  String get timerStatusReady => 'Bereit';

  @override
  String get timerStatusDone => 'Fertig';

  @override
  String get timerCoffee => 'Kaffee';

  @override
  String get timerSelectCoffee => '– Kaffee wählen –';

  @override
  String get timerCoffeeInStock => 'Vorrat';

  @override
  String get timerRecipe => 'Rezept';

  @override
  String get timerFreeMode => 'Freier Modus (ohne Phasen)';

  @override
  String get timerMethod => 'Methode';

  @override
  String get timerDose => 'Dosis';

  @override
  String get timerRatio => 'Ratio';

  @override
  String get timerWater => 'Wasser';

  @override
  String get timerTemperature => 'Temperatur';

  @override
  String get timerBloom => 'Bloom';

  @override
  String timerDecrease(String label) {
    return '$label verringern';
  }

  @override
  String timerIncrease(String label) {
    return '$label erhöhen';
  }

  @override
  String timerPhaseWater(String add, String target) {
    return '+$add g → Ziel $target g';
  }

  @override
  String timerPhaseNoWater(String seconds) {
    return 'Kein Wasser · $seconds s';
  }

  @override
  String timerSemantics(String elapsed) {
    return 'Timer $elapsed';
  }

  @override
  String timerSemanticsOfTotal(String elapsed, String total) {
    return 'Timer $elapsed von $total';
  }

  @override
  String get timerWeight => 'Gewicht';

  @override
  String get timerFlowRate => 'Flow-Rate';

  @override
  String get timerScale => 'Waage';

  @override
  String get timerTare => 'Tara';

  @override
  String get timerDisconnect => 'Trennen';

  @override
  String get timerTargetWater => 'Soll-Wassermenge';

  @override
  String get timerPhaseTarget => 'Phasenziel';

  @override
  String get timerConnecting => 'Verbinde…';

  @override
  String get timerConnectScale => 'Bluetooth-Waage verbinden';

  @override
  String get timerManualMode =>
      'Manueller Modus – dieser Browser unterstützt kein Web Bluetooth (z. B. Safari/iPadOS).';

  @override
  String get timerPause => 'Pause';

  @override
  String get timerResume => 'Weiter';

  @override
  String get timerStart => 'Start';

  @override
  String get timerReset => 'Zurücksetzen';

  @override
  String get timerFinish => 'Abschließen & Loggen';

  @override
  String timerNext(String seconds, String title) {
    return 'noch $seconds s → $title';
  }

  @override
  String get timerSoundOn => 'Signaltöne einschalten';

  @override
  String get timerSoundOff => 'Signaltöne ausschalten';
}
