import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
  ];

  /// No description provided for @brewsLogBrew.
  ///
  /// In de, this message translates to:
  /// **'Brühung loggen'**
  String get brewsLogBrew;

  /// No description provided for @brewsLogTitle.
  ///
  /// In de, this message translates to:
  /// **'Mein Brüh-Log'**
  String get brewsLogTitle;

  /// No description provided for @brewsEmptyTitle.
  ///
  /// In de, this message translates to:
  /// **'Noch keine Brühungen'**
  String get brewsEmptyTitle;

  /// No description provided for @brewsEmptyMessage.
  ///
  /// In de, this message translates to:
  /// **'Starte den Brüh-Assistenten oder logge eine Brühung direkt.'**
  String get brewsEmptyMessage;

  /// No description provided for @brewsToAssistant.
  ///
  /// In de, this message translates to:
  /// **'Zum Brüh-Assistenten'**
  String get brewsToAssistant;

  /// No description provided for @brewsNoMatchesTitle.
  ///
  /// In de, this message translates to:
  /// **'Keine Treffer'**
  String get brewsNoMatchesTitle;

  /// No description provided for @brewsNoMatchesMessage.
  ///
  /// In de, this message translates to:
  /// **'Filter anpassen.'**
  String get brewsNoMatchesMessage;

  /// No description provided for @brewsFilterAllCoffees.
  ///
  /// In de, this message translates to:
  /// **'Alle Sorten'**
  String get brewsFilterAllCoffees;

  /// No description provided for @brewsFilterCoffee.
  ///
  /// In de, this message translates to:
  /// **'Sorte'**
  String get brewsFilterCoffee;

  /// No description provided for @brewsFilterAllMethods.
  ///
  /// In de, this message translates to:
  /// **'Alle Methoden'**
  String get brewsFilterAllMethods;

  /// No description provided for @brewsFilterAnyRating.
  ///
  /// In de, this message translates to:
  /// **'Jede Bewertung'**
  String get brewsFilterAnyRating;

  /// No description provided for @brewsFilterMinRating.
  ///
  /// In de, this message translates to:
  /// **'ab {rating} ★'**
  String brewsFilterMinRating(String rating);

  /// No description provided for @brewsDeletedCoffee.
  ///
  /// In de, this message translates to:
  /// **'Gelöschte Sorte'**
  String get brewsDeletedCoffee;

  /// No description provided for @brewsDetailTitle.
  ///
  /// In de, this message translates to:
  /// **'Brühung'**
  String get brewsDetailTitle;

  /// No description provided for @brewsNotFound.
  ///
  /// In de, this message translates to:
  /// **'Brühung nicht gefunden'**
  String get brewsNotFound;

  /// No description provided for @brewsDeleteTitle.
  ///
  /// In de, this message translates to:
  /// **'Brühung löschen?'**
  String get brewsDeleteTitle;

  /// No description provided for @brewsDeleteMessage.
  ///
  /// In de, this message translates to:
  /// **'Die Dosis von {dose} wird dem Bestand wieder gutgeschrieben.'**
  String brewsDeleteMessage(String dose);

  /// No description provided for @brewsDeleted.
  ///
  /// In de, this message translates to:
  /// **'Brühung gelöscht'**
  String get brewsDeleted;

  /// No description provided for @brewsMoreActions.
  ///
  /// In de, this message translates to:
  /// **'Weitere Aktionen'**
  String get brewsMoreActions;

  /// No description provided for @brewsGoToCoffee.
  ///
  /// In de, this message translates to:
  /// **'Zur Sorte'**
  String get brewsGoToCoffee;

  /// No description provided for @brewsFlavorWheel.
  ///
  /// In de, this message translates to:
  /// **'Geschmacksrad'**
  String get brewsFlavorWheel;

  /// No description provided for @brewsFlavorWheelSemantics.
  ///
  /// In de, this message translates to:
  /// **'Geschmacksrad: {values}'**
  String brewsFlavorWheelSemantics(String values);

  /// No description provided for @brewsLegendThisBrew.
  ///
  /// In de, this message translates to:
  /// **'Diese Brühung'**
  String get brewsLegendThisBrew;

  /// No description provided for @brewsLegendCoffeeAverage.
  ///
  /// In de, this message translates to:
  /// **'Ø dieser Sorte'**
  String get brewsLegendCoffeeAverage;

  /// No description provided for @brewsNoSensory.
  ///
  /// In de, this message translates to:
  /// **'Keine Sensorik-Werte erfasst. Über „Bearbeiten“ ergänzen.'**
  String get brewsNoSensory;

  /// No description provided for @brewsParameters.
  ///
  /// In de, this message translates to:
  /// **'Parameter'**
  String get brewsParameters;

  /// No description provided for @brewsDose.
  ///
  /// In de, this message translates to:
  /// **'Dosis'**
  String get brewsDose;

  /// No description provided for @brewsWater.
  ///
  /// In de, this message translates to:
  /// **'Wasser'**
  String get brewsWater;

  /// No description provided for @brewsRatio.
  ///
  /// In de, this message translates to:
  /// **'Ratio'**
  String get brewsRatio;

  /// No description provided for @brewsTemperature.
  ///
  /// In de, this message translates to:
  /// **'Temperatur'**
  String get brewsTemperature;

  /// No description provided for @brewsBrewTimeTile.
  ///
  /// In de, this message translates to:
  /// **'Durchlaufzeit'**
  String get brewsBrewTimeTile;

  /// No description provided for @brewsGrindSize.
  ///
  /// In de, this message translates to:
  /// **'Mahlgrad'**
  String get brewsGrindSize;

  /// No description provided for @brewsNotes.
  ///
  /// In de, this message translates to:
  /// **'Notizen'**
  String get brewsNotes;

  /// No description provided for @brewsNoNotes.
  ///
  /// In de, this message translates to:
  /// **'Keine Notizen.'**
  String get brewsNoNotes;

  /// No description provided for @brewsRepeatRecipe.
  ///
  /// In de, this message translates to:
  /// **'Dieses Rezept wiederholen'**
  String get brewsRepeatRecipe;

  /// No description provided for @brewsLogWithParams.
  ///
  /// In de, this message translates to:
  /// **'Direkt mit diesen Parametern loggen'**
  String get brewsLogWithParams;

  /// No description provided for @brewsAcidity.
  ///
  /// In de, this message translates to:
  /// **'Säure'**
  String get brewsAcidity;

  /// No description provided for @brewsSweetness.
  ///
  /// In de, this message translates to:
  /// **'Süße'**
  String get brewsSweetness;

  /// No description provided for @brewsBody.
  ///
  /// In de, this message translates to:
  /// **'Körper'**
  String get brewsBody;

  /// No description provided for @brewsBitterness.
  ///
  /// In de, this message translates to:
  /// **'Bitterkeit'**
  String get brewsBitterness;

  /// No description provided for @brewsAroma.
  ///
  /// In de, this message translates to:
  /// **'Aroma'**
  String get brewsAroma;

  /// No description provided for @brewsEditTitle.
  ///
  /// In de, this message translates to:
  /// **'Brühung bearbeiten'**
  String get brewsEditTitle;

  /// No description provided for @brewsNoBrewForCoffee.
  ///
  /// In de, this message translates to:
  /// **'Für diese Sorte gibt es noch keine Brühung.'**
  String get brewsNoBrewForCoffee;

  /// No description provided for @brewsParamsApplied.
  ///
  /// In de, this message translates to:
  /// **'Parameter vom {date} übernommen'**
  String brewsParamsApplied(String date);

  /// No description provided for @brewsDepleted.
  ///
  /// In de, this message translates to:
  /// **'„{name}“ ist aufgebraucht (Bestand ≤ 0 g).'**
  String brewsDepleted(String name);

  /// No description provided for @brewsMoveToArchive.
  ///
  /// In de, this message translates to:
  /// **'Ins Archiv'**
  String get brewsMoveToArchive;

  /// No description provided for @brewsSavedDeducted.
  ///
  /// In de, this message translates to:
  /// **'Brühung gespeichert – {dose} vom Bestand abgezogen'**
  String brewsSavedDeducted(String dose);

  /// No description provided for @brewsChangesSaved.
  ///
  /// In de, this message translates to:
  /// **'Änderungen gespeichert'**
  String get brewsChangesSaved;

  /// No description provided for @brewsSectionCoffeeRecipe.
  ///
  /// In de, this message translates to:
  /// **'Kaffee & Rezept'**
  String get brewsSectionCoffeeRecipe;

  /// No description provided for @brewsCoffeeRequired.
  ///
  /// In de, this message translates to:
  /// **'Kaffee *'**
  String get brewsCoffeeRequired;

  /// No description provided for @brewsSelectCoffee.
  ///
  /// In de, this message translates to:
  /// **'Bitte eine Sorte wählen'**
  String get brewsSelectCoffee;

  /// No description provided for @brewsTakeLast.
  ///
  /// In de, this message translates to:
  /// **'Letzte Parameter dieser Sorte übernehmen'**
  String get brewsTakeLast;

  /// No description provided for @brewsRecipeOptional.
  ///
  /// In de, this message translates to:
  /// **'Rezept (optional)'**
  String get brewsRecipeOptional;

  /// No description provided for @brewsDateTime.
  ///
  /// In de, this message translates to:
  /// **'Zeitpunkt'**
  String get brewsDateTime;

  /// No description provided for @brewsMethod.
  ///
  /// In de, this message translates to:
  /// **'Methode'**
  String get brewsMethod;

  /// No description provided for @brewsYield.
  ///
  /// In de, this message translates to:
  /// **'Ertrag'**
  String get brewsYield;

  /// No description provided for @brewsRatioValue.
  ///
  /// In de, this message translates to:
  /// **'Ratio: {ratio}'**
  String brewsRatioValue(String ratio);

  /// No description provided for @brewsOverdraw.
  ///
  /// In de, this message translates to:
  /// **'Nur noch {available} im Bestand – es werden höchstens {available} abgezogen.'**
  String brewsOverdraw(String available);

  /// No description provided for @brewsWaterTemp.
  ///
  /// In de, this message translates to:
  /// **'Wassertemperatur'**
  String get brewsWaterTemp;

  /// No description provided for @brewsBrewTime.
  ///
  /// In de, this message translates to:
  /// **'Brühzeit'**
  String get brewsBrewTime;

  /// No description provided for @brewsBrewTimeHint.
  ///
  /// In de, this message translates to:
  /// **'m:ss, z. B. 2:45'**
  String get brewsBrewTimeHint;

  /// No description provided for @brewsBrewTimeFormat.
  ///
  /// In de, this message translates to:
  /// **'Format m:ss'**
  String get brewsBrewTimeFormat;

  /// No description provided for @brewsGrinder.
  ///
  /// In de, this message translates to:
  /// **'Mühle'**
  String get brewsGrinder;

  /// No description provided for @brewsGrindHint.
  ///
  /// In de, this message translates to:
  /// **'z. B. 22 Klicks'**
  String get brewsGrindHint;

  /// No description provided for @brewsSectionRating.
  ///
  /// In de, this message translates to:
  /// **'Bewertung & Sensorik'**
  String get brewsSectionRating;

  /// No description provided for @brewsNotesHint.
  ///
  /// In de, this message translates to:
  /// **'Geschmackseindrücke, Anpassungen für das nächste Mal…'**
  String get brewsNotesHint;

  /// No description provided for @brewsSaveBrew.
  ///
  /// In de, this message translates to:
  /// **'Brühung speichern'**
  String get brewsSaveBrew;

  /// No description provided for @brewsNotRated.
  ///
  /// In de, this message translates to:
  /// **'nicht bewertet'**
  String get brewsNotRated;

  /// No description provided for @brewsBag.
  ///
  /// In de, this message translates to:
  /// **'Packung'**
  String get brewsBag;

  /// No description provided for @brewsBagAuto.
  ///
  /// In de, this message translates to:
  /// **'Automatisch (offene, älteste zuerst)'**
  String get brewsBagAuto;

  /// No description provided for @brewsBagRoasted.
  ///
  /// In de, this message translates to:
  /// **'geröstet {date}'**
  String brewsBagRoasted(String date);

  /// No description provided for @brewsSearchHint.
  ///
  /// In de, this message translates to:
  /// **'Notizen, Kaffee, Rezept oder Mühle suchen…'**
  String get brewsSearchHint;

  /// No description provided for @brewsClearSearch.
  ///
  /// In de, this message translates to:
  /// **'Suche löschen'**
  String get brewsClearSearch;

  /// No description provided for @brewsPeriodAll.
  ///
  /// In de, this message translates to:
  /// **'Alle Zeiten'**
  String get brewsPeriodAll;

  /// No description provided for @brewsPeriodDays.
  ///
  /// In de, this message translates to:
  /// **'Letzte {days} Tage'**
  String brewsPeriodDays(String days);

  /// No description provided for @brewsPeriodYear.
  ///
  /// In de, this message translates to:
  /// **'Dieses Jahr'**
  String get brewsPeriodYear;

  /// No description provided for @brewsPeriodCustom.
  ///
  /// In de, this message translates to:
  /// **'Zeitraum wählen …'**
  String get brewsPeriodCustom;

  /// No description provided for @brewsSectionMeasurements.
  ///
  /// In de, this message translates to:
  /// **'Messwerte (optional)'**
  String get brewsSectionMeasurements;

  /// No description provided for @brewsBeverage.
  ///
  /// In de, this message translates to:
  /// **'Getränkemenge'**
  String get brewsBeverage;

  /// No description provided for @brewsBeverageEstimated.
  ///
  /// In de, this message translates to:
  /// **'Getränkemenge geschätzt'**
  String get brewsBeverageEstimated;

  /// No description provided for @brewsExtraction.
  ///
  /// In de, this message translates to:
  /// **'Extraktion'**
  String get brewsExtraction;

  /// No description provided for @brewsExtractionValue.
  ///
  /// In de, this message translates to:
  /// **'Extraktion: {value} %'**
  String brewsExtractionValue(String value);

  /// No description provided for @brewsWaterRecipe.
  ///
  /// In de, this message translates to:
  /// **'Wasser / Wasserrezept'**
  String get brewsWaterRecipe;

  /// No description provided for @brewsWaterRecipeHint.
  ///
  /// In de, this message translates to:
  /// **'z. B. Volvic, Third Wave Water'**
  String get brewsWaterRecipeHint;

  /// No description provided for @brewsWaterHardness.
  ///
  /// In de, this message translates to:
  /// **'Wasserhärte'**
  String get brewsWaterHardness;

  /// No description provided for @brewsPressure.
  ///
  /// In de, this message translates to:
  /// **'Druck'**
  String get brewsPressure;

  /// No description provided for @brewsPreinfusion.
  ///
  /// In de, this message translates to:
  /// **'Preinfusion'**
  String get brewsPreinfusion;

  /// No description provided for @coffeesOpened.
  ///
  /// In de, this message translates to:
  /// **'„{name}“ geöffnet'**
  String coffeesOpened(String name);

  /// No description provided for @coffeesArchived.
  ///
  /// In de, this message translates to:
  /// **'„{name}“ ins Archiv verschoben'**
  String coffeesArchived(String name);

  /// No description provided for @coffeesReactivated.
  ///
  /// In de, this message translates to:
  /// **'„{name}“ wieder aktiv'**
  String coffeesReactivated(String name);

  /// No description provided for @coffeesAddedToShopping.
  ///
  /// In de, this message translates to:
  /// **'„{name}“ auf die Einkaufsliste gesetzt'**
  String coffeesAddedToShopping(String name);

  /// No description provided for @coffeesShow.
  ///
  /// In de, this message translates to:
  /// **'Anzeigen'**
  String get coffeesShow;

  /// No description provided for @coffeesDeleteTitle.
  ///
  /// In de, this message translates to:
  /// **'„{name}“ löschen?'**
  String coffeesDeleteTitle(String name);

  /// No description provided for @coffeesDeleteMessageNone.
  ///
  /// In de, this message translates to:
  /// **'Die Sorte wird endgültig gelöscht.'**
  String get coffeesDeleteMessageNone;

  /// No description provided for @coffeesDeleteMessageBrews.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{Die zugehörige Brühung wird ebenfalls gelöscht und fehlen danach in Brüh-Log, Statistik und Export. Tipp: Aufgebrauchte Packungen besser ins Archiv („Leer“) verschieben – dann bleibt alles erhalten.} other{Alle {count} zugehörigen Brühungen werden ebenfalls gelöscht und fehlen danach in Brüh-Log, Statistik und Export. Tipp: Aufgebrauchte Packungen besser ins Archiv („Leer“) verschieben – dann bleibt alles erhalten.}}'**
  String coffeesDeleteMessageBrews(int count);

  /// No description provided for @coffeesDeleted.
  ///
  /// In de, this message translates to:
  /// **'„{name}“ gelöscht'**
  String coffeesDeleted(String name);

  /// No description provided for @coffeesFavoriteRemove.
  ///
  /// In de, this message translates to:
  /// **'Favorit entfernen'**
  String get coffeesFavoriteRemove;

  /// No description provided for @coffeesFavoriteAdd.
  ///
  /// In de, this message translates to:
  /// **'Als Favorit markieren'**
  String get coffeesFavoriteAdd;

  /// No description provided for @coffeesNotes.
  ///
  /// In de, this message translates to:
  /// **'Noten: {notes}'**
  String coffeesNotes(String notes);

  /// No description provided for @coffeesUsedUp.
  ///
  /// In de, this message translates to:
  /// **'Aufgebraucht'**
  String get coffeesUsedUp;

  /// No description provided for @coffeesGramsLeft.
  ///
  /// In de, this message translates to:
  /// **'{grams} g übrig'**
  String coffeesGramsLeft(String grams);

  /// No description provided for @coffeesShelfRemaining.
  ///
  /// In de, this message translates to:
  /// **'Noch ~{remaining} g / {bag} g'**
  String coffeesShelfRemaining(String remaining, String bag);

  /// No description provided for @coffeesSealed.
  ///
  /// In de, this message translates to:
  /// **'versiegelt'**
  String get coffeesSealed;

  /// No description provided for @coffeesOpen.
  ///
  /// In de, this message translates to:
  /// **'Öffnen'**
  String get coffeesOpen;

  /// No description provided for @coffeesBoughtOn.
  ///
  /// In de, this message translates to:
  /// **'Gekauft am {date}'**
  String coffeesBoughtOn(String date);

  /// No description provided for @coffeesReorder.
  ///
  /// In de, this message translates to:
  /// **'Nachbestellen'**
  String get coffeesReorder;

  /// No description provided for @coffeesCoffee.
  ///
  /// In de, this message translates to:
  /// **'Kaffee'**
  String get coffeesCoffee;

  /// No description provided for @coffeesNotFound.
  ///
  /// In de, this message translates to:
  /// **'Kaffee nicht gefunden'**
  String get coffeesNotFound;

  /// No description provided for @coffeesFavorite.
  ///
  /// In de, this message translates to:
  /// **'Favorit'**
  String get coffeesFavorite;

  /// No description provided for @coffeesRemaining.
  ///
  /// In de, this message translates to:
  /// **'Restmenge'**
  String get coffeesRemaining;

  /// No description provided for @coffeesBrewCount.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{1 Brühung} other{{count} Brühungen}}'**
  String coffeesBrewCount(int count);

  /// No description provided for @coffeesOpenBag.
  ///
  /// In de, this message translates to:
  /// **'Packung öffnen'**
  String get coffeesOpenBag;

  /// No description provided for @coffeesStartAssistant.
  ///
  /// In de, this message translates to:
  /// **'Brüh-Assistent starten'**
  String get coffeesStartAssistant;

  /// No description provided for @coffeesLog.
  ///
  /// In de, this message translates to:
  /// **'Loggen'**
  String get coffeesLog;

  /// No description provided for @coffeesBuyAgain.
  ///
  /// In de, this message translates to:
  /// **'Nachkaufen'**
  String get coffeesBuyAgain;

  /// No description provided for @coffeesStartMethodBrew.
  ///
  /// In de, this message translates to:
  /// **'{method}-Brühung starten'**
  String coffeesStartMethodBrew(String method);

  /// No description provided for @coffeesOrigin.
  ///
  /// In de, this message translates to:
  /// **'Herkunft'**
  String get coffeesOrigin;

  /// No description provided for @coffeesRegion.
  ///
  /// In de, this message translates to:
  /// **'Region'**
  String get coffeesRegion;

  /// No description provided for @coffeesProcess.
  ///
  /// In de, this message translates to:
  /// **'Aufbereitung'**
  String get coffeesProcess;

  /// No description provided for @coffeesAltitude.
  ///
  /// In de, this message translates to:
  /// **'Anbauhöhe'**
  String get coffeesAltitude;

  /// No description provided for @coffeesRoastLevel.
  ///
  /// In de, this message translates to:
  /// **'Röstgrad'**
  String get coffeesRoastLevel;

  /// No description provided for @coffeesPrice.
  ///
  /// In de, this message translates to:
  /// **'Preis'**
  String get coffeesPrice;

  /// No description provided for @coffeesRoastDate.
  ///
  /// In de, this message translates to:
  /// **'Röstdatum'**
  String get coffeesRoastDate;

  /// No description provided for @coffeesLevelHigh.
  ///
  /// In de, this message translates to:
  /// **'Hoch'**
  String get coffeesLevelHigh;

  /// No description provided for @coffeesLevelMedium.
  ///
  /// In de, this message translates to:
  /// **'Mittel'**
  String get coffeesLevelMedium;

  /// No description provided for @coffeesLevelLow.
  ///
  /// In de, this message translates to:
  /// **'Niedrig'**
  String get coffeesLevelLow;

  /// No description provided for @coffeesSensoryEmpty.
  ///
  /// In de, this message translates to:
  /// **'Sensorik-Ø erscheint nach der ersten bewerteten Brühung.'**
  String get coffeesSensoryEmpty;

  /// No description provided for @coffeesAcidity.
  ///
  /// In de, this message translates to:
  /// **'Säure'**
  String get coffeesAcidity;

  /// No description provided for @coffeesSweetness.
  ///
  /// In de, this message translates to:
  /// **'Süße'**
  String get coffeesSweetness;

  /// No description provided for @coffeesBody.
  ///
  /// In de, this message translates to:
  /// **'Körper'**
  String get coffeesBody;

  /// No description provided for @coffeesBitterness.
  ///
  /// In de, this message translates to:
  /// **'Bitterkeit'**
  String get coffeesBitterness;

  /// No description provided for @coffeesAroma.
  ///
  /// In de, this message translates to:
  /// **'Aroma'**
  String get coffeesAroma;

  /// No description provided for @coffeesMoreActions.
  ///
  /// In de, this message translates to:
  /// **'Weitere Aktionen'**
  String get coffeesMoreActions;

  /// No description provided for @coffeesShowBrews.
  ///
  /// In de, this message translates to:
  /// **'Brühungen anzeigen'**
  String get coffeesShowBrews;

  /// No description provided for @coffeesMarkEmpty.
  ///
  /// In de, this message translates to:
  /// **'Als aufgebraucht markieren'**
  String get coffeesMarkEmpty;

  /// No description provided for @coffeesReactivate.
  ///
  /// In de, this message translates to:
  /// **'Wieder aktivieren'**
  String get coffeesReactivate;

  /// No description provided for @coffeesFilterAll.
  ///
  /// In de, this message translates to:
  /// **'Alle'**
  String get coffeesFilterAll;

  /// No description provided for @coffeesFilterActive.
  ///
  /// In de, this message translates to:
  /// **'Aktiv'**
  String get coffeesFilterActive;

  /// No description provided for @coffeesFilterStock.
  ///
  /// In de, this message translates to:
  /// **'Vorrat'**
  String get coffeesFilterStock;

  /// No description provided for @coffeesFilterEmpty.
  ///
  /// In de, this message translates to:
  /// **'Leer'**
  String get coffeesFilterEmpty;

  /// No description provided for @coffeesFilterFavorites.
  ///
  /// In de, this message translates to:
  /// **'Favoriten'**
  String get coffeesFilterFavorites;

  /// No description provided for @coffeesFilterLight.
  ///
  /// In de, this message translates to:
  /// **'Hell'**
  String get coffeesFilterLight;

  /// No description provided for @coffeesFilterMedium.
  ///
  /// In de, this message translates to:
  /// **'Mittel'**
  String get coffeesFilterMedium;

  /// No description provided for @coffeesFilterDark.
  ///
  /// In de, this message translates to:
  /// **'Dunkel'**
  String get coffeesFilterDark;

  /// No description provided for @coffeesAdd.
  ///
  /// In de, this message translates to:
  /// **'Kaffee hinzufügen'**
  String get coffeesAdd;

  /// No description provided for @coffeesMyStock.
  ///
  /// In de, this message translates to:
  /// **'Mein Vorrat'**
  String get coffeesMyStock;

  /// No description provided for @coffeesListTitle.
  ///
  /// In de, this message translates to:
  /// **'Kaffeeliste'**
  String get coffeesListTitle;

  /// No description provided for @coffeesCatalog.
  ///
  /// In de, this message translates to:
  /// **'Katalog'**
  String get coffeesCatalog;

  /// No description provided for @coffeesShelf.
  ///
  /// In de, this message translates to:
  /// **'Regal'**
  String get coffeesShelf;

  /// No description provided for @coffeesRoasterFilter.
  ///
  /// In de, this message translates to:
  /// **'Rösterei: {name}'**
  String coffeesRoasterFilter(String name);

  /// No description provided for @coffeesEmptyTitle.
  ///
  /// In de, this message translates to:
  /// **'Noch keine Kaffees'**
  String get coffeesEmptyTitle;

  /// No description provided for @coffeesEmptyMessage.
  ///
  /// In de, this message translates to:
  /// **'Lege deine erste Packung an – aus der Liste importieren oder manuell erfassen.'**
  String get coffeesEmptyMessage;

  /// No description provided for @coffeesNoResults.
  ///
  /// In de, this message translates to:
  /// **'Keine Treffer'**
  String get coffeesNoResults;

  /// No description provided for @coffeesNoResultsMessage.
  ///
  /// In de, this message translates to:
  /// **'Suchbegriff oder Filter anpassen.'**
  String get coffeesNoResultsMessage;

  /// No description provided for @coffeesSearchHint.
  ///
  /// In de, this message translates to:
  /// **'Kaffeesorte, Herkunft oder Rösterei suchen…'**
  String get coffeesSearchHint;

  /// No description provided for @coffeesClearSearch.
  ///
  /// In de, this message translates to:
  /// **'Suche leeren'**
  String get coffeesClearSearch;

  /// No description provided for @coffeesShelfActive.
  ///
  /// In de, this message translates to:
  /// **'Geöffnet / Aktiv'**
  String get coffeesShelfActive;

  /// No description provided for @coffeesShelfActiveShort.
  ///
  /// In de, this message translates to:
  /// **'Aktiv'**
  String get coffeesShelfActiveShort;

  /// No description provided for @coffeesShelfStock.
  ///
  /// In de, this message translates to:
  /// **'Ungeöffnet / Vorrat'**
  String get coffeesShelfStock;

  /// No description provided for @coffeesShelfStockShort.
  ///
  /// In de, this message translates to:
  /// **'Vorrat'**
  String get coffeesShelfStockShort;

  /// No description provided for @coffeesShelfEmpty.
  ///
  /// In de, this message translates to:
  /// **'Aufgebraucht / Archiv'**
  String get coffeesShelfEmpty;

  /// No description provided for @coffeesShelfEmptyShort.
  ///
  /// In de, this message translates to:
  /// **'Archiv'**
  String get coffeesShelfEmptyShort;

  /// No description provided for @coffeesNoBags.
  ///
  /// In de, this message translates to:
  /// **'Keine Packungen'**
  String get coffeesNoBags;

  /// No description provided for @coffeesEditTitle.
  ///
  /// In de, this message translates to:
  /// **'Kaffee bearbeiten'**
  String get coffeesEditTitle;

  /// No description provided for @coffeesTabImport.
  ///
  /// In de, this message translates to:
  /// **'Aus Liste importieren'**
  String get coffeesTabImport;

  /// No description provided for @coffeesTabManual.
  ///
  /// In de, this message translates to:
  /// **'Ergänzen / Manuell'**
  String get coffeesTabManual;

  /// No description provided for @coffeesImageLoadFailed.
  ///
  /// In de, this message translates to:
  /// **'Bild konnte nicht geladen werden: {error}'**
  String coffeesImageLoadFailed(String error);

  /// No description provided for @coffeesPickFirst.
  ///
  /// In de, this message translates to:
  /// **'Bitte zuerst eine Sorte aus der Liste wählen oder manuell erfassen.'**
  String get coffeesPickFirst;

  /// No description provided for @coffeesChangesSaved.
  ///
  /// In de, this message translates to:
  /// **'Änderungen gespeichert'**
  String get coffeesChangesSaved;

  /// No description provided for @coffeesAdded.
  ///
  /// In de, this message translates to:
  /// **'„{name}“ hinzugefügt'**
  String coffeesAdded(String name);

  /// No description provided for @coffeesSectionBasics.
  ///
  /// In de, this message translates to:
  /// **'Stammdaten'**
  String get coffeesSectionBasics;

  /// No description provided for @coffeesNameLabel.
  ///
  /// In de, this message translates to:
  /// **'Name *'**
  String get coffeesNameLabel;

  /// No description provided for @coffeesNameRequired.
  ///
  /// In de, this message translates to:
  /// **'Bitte einen Namen angeben'**
  String get coffeesNameRequired;

  /// No description provided for @coffeesRoaster.
  ///
  /// In de, this message translates to:
  /// **'Rösterei'**
  String get coffeesRoaster;

  /// No description provided for @coffeesRoasterLinked.
  ///
  /// In de, this message translates to:
  /// **'Mit gespeicherter Rösterei verknüpft'**
  String get coffeesRoasterLinked;

  /// No description provided for @coffeesRoasterHelper.
  ///
  /// In de, this message translates to:
  /// **'Tippen für Vorschläge aus „Röstereien“'**
  String get coffeesRoasterHelper;

  /// No description provided for @coffeesCountry.
  ///
  /// In de, this message translates to:
  /// **'Herkunftsland'**
  String get coffeesCountry;

  /// No description provided for @coffeesAltitudeHint.
  ///
  /// In de, this message translates to:
  /// **'z. B. 1950m'**
  String get coffeesAltitudeHint;

  /// No description provided for @coffeesTastingNotes.
  ///
  /// In de, this message translates to:
  /// **'Geschmacksnoten'**
  String get coffeesTastingNotes;

  /// No description provided for @coffeesSectionPurchase.
  ///
  /// In de, this message translates to:
  /// **'Kauf & Bestand'**
  String get coffeesSectionPurchase;

  /// No description provided for @coffeesPurchaseDate.
  ///
  /// In de, this message translates to:
  /// **'Kaufdatum'**
  String get coffeesPurchaseDate;

  /// No description provided for @coffeesBagSize.
  ///
  /// In de, this message translates to:
  /// **'Packungsgröße'**
  String get coffeesBagSize;

  /// No description provided for @coffeesRemainingCorrection.
  ///
  /// In de, this message translates to:
  /// **'Restmenge (Korrektur)'**
  String get coffeesRemainingCorrection;

  /// No description provided for @coffeesStatus.
  ///
  /// In de, this message translates to:
  /// **'Status'**
  String get coffeesStatus;

  /// No description provided for @coffeesSectionPhoto.
  ///
  /// In de, this message translates to:
  /// **'Foto'**
  String get coffeesSectionPhoto;

  /// No description provided for @coffeesReplacePhoto.
  ///
  /// In de, this message translates to:
  /// **'Foto ersetzen'**
  String get coffeesReplacePhoto;

  /// No description provided for @coffeesChoosePhoto.
  ///
  /// In de, this message translates to:
  /// **'Foto auswählen'**
  String get coffeesChoosePhoto;

  /// No description provided for @coffeesRemove.
  ///
  /// In de, this message translates to:
  /// **'Entfernen'**
  String get coffeesRemove;

  /// No description provided for @coffeesPhotoHint.
  ///
  /// In de, this message translates to:
  /// **'Wird auf max. 1200 px Breite verkleinert.'**
  String get coffeesPhotoHint;

  /// No description provided for @coffeesImportSearchHint.
  ///
  /// In de, this message translates to:
  /// **'Sorte, Land, Region oder Geschmack suchen…'**
  String get coffeesImportSearchHint;

  /// No description provided for @coffeesImportLocal.
  ///
  /// In de, this message translates to:
  /// **'Lokale Stammdaten ({count} Treffer). Externe API in den Einstellungen konfigurierbar.'**
  String coffeesImportLocal(int count);

  /// No description provided for @coffeesImportFallback.
  ///
  /// In de, this message translates to:
  /// **'Externe API nicht erreichbar – lokale Liste wird verwendet.'**
  String get coffeesImportFallback;

  /// No description provided for @coffeesImportExternal.
  ///
  /// In de, this message translates to:
  /// **'Treffer aus externer Kaffee-API'**
  String get coffeesImportExternal;

  /// No description provided for @coffeesImportEmptyMessage.
  ///
  /// In de, this message translates to:
  /// **'Im Tab „{tab}“ lässt sich jede Sorte frei erfassen.'**
  String coffeesImportEmptyMessage(String tab);

  /// No description provided for @coffeesBags.
  ///
  /// In de, this message translates to:
  /// **'Packungen'**
  String get coffeesBags;

  /// No description provided for @coffeesBagAdd.
  ///
  /// In de, this message translates to:
  /// **'Packung hinzufügen'**
  String get coffeesBagAdd;

  /// No description provided for @coffeesBagEdit.
  ///
  /// In de, this message translates to:
  /// **'Packung bearbeiten'**
  String get coffeesBagEdit;

  /// No description provided for @coffeesBagAdded.
  ///
  /// In de, this message translates to:
  /// **'Packung für „{name}“ hinzugefügt'**
  String coffeesBagAdded(String name);

  /// No description provided for @coffeesBagDeleteTitle.
  ///
  /// In de, this message translates to:
  /// **'Packung löschen?'**
  String get coffeesBagDeleteTitle;

  /// No description provided for @coffeesBagDeleteMessage.
  ///
  /// In de, this message translates to:
  /// **'Die Brühungen aus dieser Packung bleiben im Brüh-Log. Tipp: Aufgebrauchte Packungen als leer markieren, dann zählt der Kaufpreis weiter in der Statistik.'**
  String get coffeesBagDeleteMessage;

  /// No description provided for @coffeesBagDeleted.
  ///
  /// In de, this message translates to:
  /// **'Packung gelöscht'**
  String get coffeesBagDeleted;

  /// No description provided for @coffeesBagsNone.
  ///
  /// In de, this message translates to:
  /// **'Keine Packung vorhanden.'**
  String get coffeesBagsNone;

  /// No description provided for @coffeesBagsShowEmpty.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{1 leere Packung anzeigen} other{{count} leere Packungen anzeigen}}'**
  String coffeesBagsShowEmpty(int count);

  /// No description provided for @coffeesBagsHideEmpty.
  ///
  /// In de, this message translates to:
  /// **'Leere Packungen ausblenden'**
  String get coffeesBagsHideEmpty;

  /// No description provided for @coffeesFreeze.
  ///
  /// In de, this message translates to:
  /// **'Einfrieren'**
  String get coffeesFreeze;

  /// No description provided for @coffeesThaw.
  ///
  /// In de, this message translates to:
  /// **'Auftauen'**
  String get coffeesThaw;

  /// No description provided for @coffeesFrozen.
  ///
  /// In de, this message translates to:
  /// **'„{name}“ eingefroren, das Alter bleibt stehen'**
  String coffeesFrozen(String name);

  /// No description provided for @coffeesThawed.
  ///
  /// In de, this message translates to:
  /// **'„{name}“ aufgetaut'**
  String coffeesThawed(String name);

  /// No description provided for @coffeesPeakTitle.
  ///
  /// In de, this message translates to:
  /// **'Trinkfenster'**
  String get coffeesPeakTitle;

  /// No description provided for @coffeesPeakWindow.
  ///
  /// In de, this message translates to:
  /// **'Tag {from}–{to}'**
  String coffeesPeakWindow(String from, String to);

  /// No description provided for @coffeesPeakFrom.
  ///
  /// In de, this message translates to:
  /// **'Ab'**
  String get coffeesPeakFrom;

  /// No description provided for @coffeesPeakTo.
  ///
  /// In de, this message translates to:
  /// **'Bis'**
  String get coffeesPeakTo;

  /// No description provided for @coffeesDaysUnit.
  ///
  /// In de, this message translates to:
  /// **'Tage nach Röstung'**
  String get coffeesDaysUnit;

  /// No description provided for @coffeesPeakHelper.
  ///
  /// In de, this message translates to:
  /// **'Leer lassen für den Standard nach Röstgrad.'**
  String get coffeesPeakHelper;

  /// No description provided for @coffeesPeakInvalid.
  ///
  /// In de, this message translates to:
  /// **'1 bis 730 Tage'**
  String get coffeesPeakInvalid;

  /// No description provided for @coffeesPeakOrder.
  ///
  /// In de, this message translates to:
  /// **'Muss nach dem Anfang liegen'**
  String get coffeesPeakOrder;

  /// No description provided for @coffeesAdjustTitle.
  ///
  /// In de, this message translates to:
  /// **'Bestand ändern'**
  String get coffeesAdjustTitle;

  /// No description provided for @coffeesAdjustCurrent.
  ///
  /// In de, this message translates to:
  /// **'{name}: noch {amount}'**
  String coffeesAdjustCurrent(String name, String amount);

  /// No description provided for @coffeesAdjustAmount.
  ///
  /// In de, this message translates to:
  /// **'Entnommen'**
  String get coffeesAdjustAmount;

  /// No description provided for @coffeesAdjustNewRemaining.
  ///
  /// In de, this message translates to:
  /// **'Tatsächlicher Rest'**
  String get coffeesAdjustNewRemaining;

  /// No description provided for @coffeesAdjustNote.
  ///
  /// In de, this message translates to:
  /// **'Notiz (optional)'**
  String get coffeesAdjustNote;

  /// No description provided for @coffeesAdjustDone.
  ///
  /// In de, this message translates to:
  /// **'Bestand geändert, noch {amount}'**
  String coffeesAdjustDone(String amount);

  /// No description provided for @coffeesAdjustUndo.
  ///
  /// In de, this message translates to:
  /// **'Rückgängig machen'**
  String get coffeesAdjustUndo;

  /// No description provided for @coffeesAdjustUndone.
  ///
  /// In de, this message translates to:
  /// **'Änderung rückgängig gemacht'**
  String get coffeesAdjustUndone;

  /// No description provided for @coffeesAdjustments.
  ///
  /// In de, this message translates to:
  /// **'Bestandsänderungen'**
  String get coffeesAdjustments;

  /// No description provided for @coffeesAdjustShowAll.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, other{Alle {count} anzeigen}}'**
  String coffeesAdjustShowAll(int count);

  /// No description provided for @coffeesReasonDialIn.
  ///
  /// In de, this message translates to:
  /// **'Mühle eingestellt'**
  String get coffeesReasonDialIn;

  /// No description provided for @coffeesReasonSpilled.
  ///
  /// In de, this message translates to:
  /// **'Verschüttet'**
  String get coffeesReasonSpilled;

  /// No description provided for @coffeesReasonGifted.
  ///
  /// In de, this message translates to:
  /// **'Verschenkt'**
  String get coffeesReasonGifted;

  /// No description provided for @coffeesReasonCorrection.
  ///
  /// In de, this message translates to:
  /// **'Korrektur'**
  String get coffeesReasonCorrection;

  /// No description provided for @coffeesReasonOther.
  ///
  /// In de, this message translates to:
  /// **'Sonstiges'**
  String get coffeesReasonOther;

  /// No description provided for @coffeesSortBy.
  ///
  /// In de, this message translates to:
  /// **'Sortierung: {sort}'**
  String coffeesSortBy(String sort);

  /// No description provided for @coffeesSortStandard.
  ///
  /// In de, this message translates to:
  /// **'Status und Favoriten'**
  String get coffeesSortStandard;

  /// No description provided for @coffeesSortName.
  ///
  /// In de, this message translates to:
  /// **'Name'**
  String get coffeesSortName;

  /// No description provided for @coffeesSortRoastNewest.
  ///
  /// In de, this message translates to:
  /// **'Frischeste Röstung zuerst'**
  String get coffeesSortRoastNewest;

  /// No description provided for @coffeesSortRoastOldest.
  ///
  /// In de, this message translates to:
  /// **'Älteste Röstung zuerst'**
  String get coffeesSortRoastOldest;

  /// No description provided for @coffeesSortRating.
  ///
  /// In de, this message translates to:
  /// **'Beste Bewertung zuerst'**
  String get coffeesSortRating;

  /// No description provided for @coffeesSortRemaining.
  ///
  /// In de, this message translates to:
  /// **'Größter Rest zuerst'**
  String get coffeesSortRemaining;

  /// No description provided for @coffeesSortLastBrewed.
  ///
  /// In de, this message translates to:
  /// **'Zuletzt gebrüht'**
  String get coffeesSortLastBrewed;

  /// No description provided for @appTitle.
  ///
  /// In de, this message translates to:
  /// **'BrewList'**
  String get appTitle;

  /// No description provided for @commonSave.
  ///
  /// In de, this message translates to:
  /// **'Speichern'**
  String get commonSave;

  /// No description provided for @commonSaving.
  ///
  /// In de, this message translates to:
  /// **'Speichert…'**
  String get commonSaving;

  /// No description provided for @commonCancel.
  ///
  /// In de, this message translates to:
  /// **'Abbrechen'**
  String get commonCancel;

  /// No description provided for @commonDelete.
  ///
  /// In de, this message translates to:
  /// **'Löschen'**
  String get commonDelete;

  /// No description provided for @commonEdit.
  ///
  /// In de, this message translates to:
  /// **'Bearbeiten'**
  String get commonEdit;

  /// No description provided for @commonClose.
  ///
  /// In de, this message translates to:
  /// **'Schließen'**
  String get commonClose;

  /// No description provided for @commonAdd.
  ///
  /// In de, this message translates to:
  /// **'Hinzufügen'**
  String get commonAdd;

  /// No description provided for @commonSearch.
  ///
  /// In de, this message translates to:
  /// **'Suchen'**
  String get commonSearch;

  /// No description provided for @commonRetry.
  ///
  /// In de, this message translates to:
  /// **'Erneut versuchen'**
  String get commonRetry;

  /// No description provided for @commonYes.
  ///
  /// In de, this message translates to:
  /// **'ja'**
  String get commonYes;

  /// No description provided for @commonNo.
  ///
  /// In de, this message translates to:
  /// **'nein'**
  String get commonNo;

  /// No description provided for @commonNone.
  ///
  /// In de, this message translates to:
  /// **'–'**
  String get commonNone;

  /// No description provided for @commonError.
  ///
  /// In de, this message translates to:
  /// **'Fehler: {error}'**
  String commonError(String error);

  /// No description provided for @commonSaveFailed.
  ///
  /// In de, this message translates to:
  /// **'Speichern fehlgeschlagen: {error}'**
  String commonSaveFailed(String error);

  /// No description provided for @coreNavCoffees.
  ///
  /// In de, this message translates to:
  /// **'Kaffeeliste'**
  String get coreNavCoffees;

  /// No description provided for @coreNavCoffeesShort.
  ///
  /// In de, this message translates to:
  /// **'Kaffee'**
  String get coreNavCoffeesShort;

  /// No description provided for @coreNavTimer.
  ///
  /// In de, this message translates to:
  /// **'Brüh-Timer'**
  String get coreNavTimer;

  /// No description provided for @coreNavTimerShort.
  ///
  /// In de, this message translates to:
  /// **'Timer'**
  String get coreNavTimerShort;

  /// No description provided for @coreNavLog.
  ///
  /// In de, this message translates to:
  /// **'Brüh-Log'**
  String get coreNavLog;

  /// No description provided for @coreNavLogShort.
  ///
  /// In de, this message translates to:
  /// **'Log'**
  String get coreNavLogShort;

  /// No description provided for @coreNavRecipes.
  ///
  /// In de, this message translates to:
  /// **'Rezepte'**
  String get coreNavRecipes;

  /// No description provided for @coreNavRoasters.
  ///
  /// In de, this message translates to:
  /// **'Röstereien'**
  String get coreNavRoasters;

  /// No description provided for @coreNavInsights.
  ///
  /// In de, this message translates to:
  /// **'Einblicke'**
  String get coreNavInsights;

  /// No description provided for @coreNavSettings.
  ///
  /// In de, this message translates to:
  /// **'Einstellungen'**
  String get coreNavSettings;

  /// No description provided for @coreFreshnessUnknown.
  ///
  /// In de, this message translates to:
  /// **'Röstdatum unbekannt'**
  String get coreFreshnessUnknown;

  /// No description provided for @coreFreshnessFuture.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{Röstung in 1 Tag} other{Röstung in {count} Tagen}}'**
  String coreFreshnessFuture(int count);

  /// No description provided for @coreFreshnessToday.
  ///
  /// In de, this message translates to:
  /// **'Heute geröstet'**
  String get coreFreshnessToday;

  /// No description provided for @coreFreshnessDaysAgo.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{Geröstet vor 1 Tag} other{Geröstet vor {count} Tagen}}'**
  String coreFreshnessDaysAgo(int count);

  /// No description provided for @coreStageOver.
  ///
  /// In de, this message translates to:
  /// **'Über {days} Tage'**
  String coreStageOver(String days);

  /// No description provided for @coreStageFrozen.
  ///
  /// In de, this message translates to:
  /// **'Eingefroren'**
  String get coreStageFrozen;

  /// No description provided for @coreStageResting.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{Ruht noch 1 Tag} other{Ruht noch {count} Tage}}'**
  String coreStageResting(int count);

  /// No description provided for @coreStagePeak.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =0{Trinkfenster endet heute} =1{Trinkfenster: noch 1 Tag} other{Trinkfenster: noch {count} Tage}}'**
  String coreStagePeak(int count);

  /// No description provided for @coreStageFading.
  ///
  /// In de, this message translates to:
  /// **'Trinkfenster vorbei'**
  String get coreStageFading;

  /// No description provided for @dataMethodVollautomat.
  ///
  /// In de, this message translates to:
  /// **'Vollautomat'**
  String get dataMethodVollautomat;

  /// No description provided for @dataMethodOther.
  ///
  /// In de, this message translates to:
  /// **'Andere'**
  String get dataMethodOther;

  /// No description provided for @dataProcessWashed.
  ///
  /// In de, this message translates to:
  /// **'Gewaschen'**
  String get dataProcessWashed;

  /// No description provided for @dataProcessNatural.
  ///
  /// In de, this message translates to:
  /// **'Natural'**
  String get dataProcessNatural;

  /// No description provided for @dataProcessHoney.
  ///
  /// In de, this message translates to:
  /// **'Honey'**
  String get dataProcessHoney;

  /// No description provided for @dataProcessAnaerobic.
  ///
  /// In de, this message translates to:
  /// **'Anaerob'**
  String get dataProcessAnaerobic;

  /// No description provided for @dataProcessOther.
  ///
  /// In de, this message translates to:
  /// **'Andere'**
  String get dataProcessOther;

  /// No description provided for @dataRoastLight.
  ///
  /// In de, this message translates to:
  /// **'Hell'**
  String get dataRoastLight;

  /// No description provided for @dataRoastMedium.
  ///
  /// In de, this message translates to:
  /// **'Mittel'**
  String get dataRoastMedium;

  /// No description provided for @dataRoastDark.
  ///
  /// In de, this message translates to:
  /// **'Dunkel'**
  String get dataRoastDark;

  /// No description provided for @dataRoastOmni.
  ///
  /// In de, this message translates to:
  /// **'Omni'**
  String get dataRoastOmni;

  /// No description provided for @dataRoastLightLong.
  ///
  /// In de, this message translates to:
  /// **'Helle Röstung'**
  String get dataRoastLightLong;

  /// No description provided for @dataRoastMediumLong.
  ///
  /// In de, this message translates to:
  /// **'Mittlere Röstung'**
  String get dataRoastMediumLong;

  /// No description provided for @dataRoastDarkLong.
  ///
  /// In de, this message translates to:
  /// **'Dunkle Röstung'**
  String get dataRoastDarkLong;

  /// No description provided for @dataRoastOmniLong.
  ///
  /// In de, this message translates to:
  /// **'Omni-Röstung'**
  String get dataRoastOmniLong;

  /// No description provided for @dataStatusActive.
  ///
  /// In de, this message translates to:
  /// **'Geöffnet'**
  String get dataStatusActive;

  /// No description provided for @dataStatusStock.
  ///
  /// In de, this message translates to:
  /// **'Vorrat'**
  String get dataStatusStock;

  /// No description provided for @dataStatusEmpty.
  ///
  /// In de, this message translates to:
  /// **'Aufgebraucht'**
  String get dataStatusEmpty;

  /// No description provided for @dataCsvDate.
  ///
  /// In de, this message translates to:
  /// **'Datum'**
  String get dataCsvDate;

  /// No description provided for @dataCsvCoffee.
  ///
  /// In de, this message translates to:
  /// **'Kaffee'**
  String get dataCsvCoffee;

  /// No description provided for @dataCsvRoaster.
  ///
  /// In de, this message translates to:
  /// **'Rösterei'**
  String get dataCsvRoaster;

  /// No description provided for @dataCsvMethod.
  ///
  /// In de, this message translates to:
  /// **'Methode'**
  String get dataCsvMethod;

  /// No description provided for @dataCsvRecipe.
  ///
  /// In de, this message translates to:
  /// **'Rezept'**
  String get dataCsvRecipe;

  /// No description provided for @dataCsvDose.
  ///
  /// In de, this message translates to:
  /// **'Dosis (g)'**
  String get dataCsvDose;

  /// No description provided for @dataCsvWater.
  ///
  /// In de, this message translates to:
  /// **'Wasser (g)'**
  String get dataCsvWater;

  /// No description provided for @dataCsvRatio.
  ///
  /// In de, this message translates to:
  /// **'Ratio'**
  String get dataCsvRatio;

  /// No description provided for @dataCsvTemp.
  ///
  /// In de, this message translates to:
  /// **'Temperatur (°C)'**
  String get dataCsvTemp;

  /// No description provided for @dataCsvGrinder.
  ///
  /// In de, this message translates to:
  /// **'Mühle'**
  String get dataCsvGrinder;

  /// No description provided for @dataCsvGrindSetting.
  ///
  /// In de, this message translates to:
  /// **'Mahlgrad'**
  String get dataCsvGrindSetting;

  /// No description provided for @dataCsvBrewTime.
  ///
  /// In de, this message translates to:
  /// **'Brühzeit (s)'**
  String get dataCsvBrewTime;

  /// No description provided for @dataCsvRating.
  ///
  /// In de, this message translates to:
  /// **'Bewertung'**
  String get dataCsvRating;

  /// No description provided for @dataCsvAcidity.
  ///
  /// In de, this message translates to:
  /// **'Säure'**
  String get dataCsvAcidity;

  /// No description provided for @dataCsvSweetness.
  ///
  /// In de, this message translates to:
  /// **'Süße'**
  String get dataCsvSweetness;

  /// No description provided for @dataCsvBody.
  ///
  /// In de, this message translates to:
  /// **'Körper'**
  String get dataCsvBody;

  /// No description provided for @dataCsvBitterness.
  ///
  /// In de, this message translates to:
  /// **'Bitterkeit'**
  String get dataCsvBitterness;

  /// No description provided for @dataCsvAroma.
  ///
  /// In de, this message translates to:
  /// **'Aroma'**
  String get dataCsvAroma;

  /// No description provided for @dataCsvNotes.
  ///
  /// In de, this message translates to:
  /// **'Notizen'**
  String get dataCsvNotes;

  /// No description provided for @dataCsvName.
  ///
  /// In de, this message translates to:
  /// **'Name'**
  String get dataCsvName;

  /// No description provided for @dataCsvCountry.
  ///
  /// In de, this message translates to:
  /// **'Land'**
  String get dataCsvCountry;

  /// No description provided for @dataCsvRegion.
  ///
  /// In de, this message translates to:
  /// **'Region'**
  String get dataCsvRegion;

  /// No description provided for @dataCsvAltitude.
  ///
  /// In de, this message translates to:
  /// **'Höhe'**
  String get dataCsvAltitude;

  /// No description provided for @dataCsvProcess.
  ///
  /// In de, this message translates to:
  /// **'Aufbereitung'**
  String get dataCsvProcess;

  /// No description provided for @dataCsvRoastLevel.
  ///
  /// In de, this message translates to:
  /// **'Röstgrad'**
  String get dataCsvRoastLevel;

  /// No description provided for @dataCsvTastingNotes.
  ///
  /// In de, this message translates to:
  /// **'Geschmacksnoten'**
  String get dataCsvTastingNotes;

  /// No description provided for @dataCsvPurchaseDate.
  ///
  /// In de, this message translates to:
  /// **'Kaufdatum'**
  String get dataCsvPurchaseDate;

  /// No description provided for @dataCsvRoastDate.
  ///
  /// In de, this message translates to:
  /// **'Röstdatum'**
  String get dataCsvRoastDate;

  /// No description provided for @dataCsvBagSize.
  ///
  /// In de, this message translates to:
  /// **'Packung (g)'**
  String get dataCsvBagSize;

  /// No description provided for @dataCsvRemaining.
  ///
  /// In de, this message translates to:
  /// **'Rest (g)'**
  String get dataCsvRemaining;

  /// No description provided for @dataCsvPrice.
  ///
  /// In de, this message translates to:
  /// **'Preis (€)'**
  String get dataCsvPrice;

  /// No description provided for @dataCsvStatus.
  ///
  /// In de, this message translates to:
  /// **'Status'**
  String get dataCsvStatus;

  /// No description provided for @dataCsvFavorite.
  ///
  /// In de, this message translates to:
  /// **'Favorit'**
  String get dataCsvFavorite;

  /// No description provided for @dataScaleNoneSelected.
  ///
  /// In de, this message translates to:
  /// **'Keine Waage ausgewählt.'**
  String get dataScaleNoneSelected;

  /// No description provided for @dataScaleNeedsHttps.
  ///
  /// In de, this message translates to:
  /// **'Web Bluetooth benötigt HTTPS oder localhost.'**
  String get dataScaleNeedsHttps;

  /// No description provided for @dataScaleConnectFailed.
  ///
  /// In de, this message translates to:
  /// **'Verbindung fehlgeschlagen: {error}'**
  String dataScaleConnectFailed(String error);

  /// No description provided for @dataScaleUnsupported.
  ///
  /// In de, this message translates to:
  /// **'Web Bluetooth nicht verfügbar'**
  String get dataScaleUnsupported;

  /// No description provided for @dataScaleNoProtocol.
  ///
  /// In de, this message translates to:
  /// **'Waage verbunden, aber kein unterstütztes Protokoll gefunden.'**
  String get dataScaleNoProtocol;

  /// No description provided for @dataLocationUnavailable.
  ///
  /// In de, this message translates to:
  /// **'Standort nicht verfügbar: {error}'**
  String dataLocationUnavailable(String error);

  /// No description provided for @dataLocationNoAccess.
  ///
  /// In de, this message translates to:
  /// **'Kein Standortzugriff'**
  String get dataLocationNoAccess;

  /// No description provided for @dataLocationNotSupported.
  ///
  /// In de, this message translates to:
  /// **'Geolocation nicht verfügbar'**
  String get dataLocationNotSupported;

  /// No description provided for @dataLocationDenied.
  ///
  /// In de, this message translates to:
  /// **'abgelehnt'**
  String get dataLocationDenied;

  /// No description provided for @dataCsvExtraction.
  ///
  /// In de, this message translates to:
  /// **'Extraktion (%)'**
  String get dataCsvExtraction;

  /// No description provided for @dataCsvBeverage.
  ///
  /// In de, this message translates to:
  /// **'Getränk (g)'**
  String get dataCsvBeverage;

  /// No description provided for @dataCsvWaterRecipe.
  ///
  /// In de, this message translates to:
  /// **'Wasser'**
  String get dataCsvWaterRecipe;

  /// No description provided for @dataCsvHardness.
  ///
  /// In de, this message translates to:
  /// **'Wasserhärte (°dH)'**
  String get dataCsvHardness;

  /// No description provided for @dataCsvPressure.
  ///
  /// In de, this message translates to:
  /// **'Druck (bar)'**
  String get dataCsvPressure;

  /// No description provided for @dataCsvPreinfusion.
  ///
  /// In de, this message translates to:
  /// **'Preinfusion (s)'**
  String get dataCsvPreinfusion;

  /// No description provided for @equipmentTitle.
  ///
  /// In de, this message translates to:
  /// **'Geräte & Wartung'**
  String get equipmentTitle;

  /// No description provided for @equipmentManage.
  ///
  /// In de, this message translates to:
  /// **'Geräte & Wartung verwalten'**
  String get equipmentManage;

  /// No description provided for @equipmentAdd.
  ///
  /// In de, this message translates to:
  /// **'Gerät hinzufügen'**
  String get equipmentAdd;

  /// No description provided for @equipmentEmpty.
  ///
  /// In de, this message translates to:
  /// **'Noch keine Geräte'**
  String get equipmentEmpty;

  /// No description provided for @equipmentEmptyMessage.
  ///
  /// In de, this message translates to:
  /// **'Lege Mühle, Brüher oder Kessel an, um sie bei Brühungen auszuwählen und an die Wartung erinnert zu werden.'**
  String get equipmentEmptyMessage;

  /// No description provided for @equipmentType.
  ///
  /// In de, this message translates to:
  /// **'Art'**
  String get equipmentType;

  /// No description provided for @equipmentName.
  ///
  /// In de, this message translates to:
  /// **'Name'**
  String get equipmentName;

  /// No description provided for @equipmentNameRequired.
  ///
  /// In de, this message translates to:
  /// **'Bitte einen Namen eingeben'**
  String get equipmentNameRequired;

  /// No description provided for @equipmentNotes.
  ///
  /// In de, this message translates to:
  /// **'Notizen'**
  String get equipmentNotes;

  /// No description provided for @equipmentTypeGrinder.
  ///
  /// In de, this message translates to:
  /// **'Mühle'**
  String get equipmentTypeGrinder;

  /// No description provided for @equipmentTypeBrewer.
  ///
  /// In de, this message translates to:
  /// **'Brüher'**
  String get equipmentTypeBrewer;

  /// No description provided for @equipmentTypeMachine.
  ///
  /// In de, this message translates to:
  /// **'Espressomaschine'**
  String get equipmentTypeMachine;

  /// No description provided for @equipmentTypeKettle.
  ///
  /// In de, this message translates to:
  /// **'Wasserkocher'**
  String get equipmentTypeKettle;

  /// No description provided for @equipmentTypeScale.
  ///
  /// In de, this message translates to:
  /// **'Waage'**
  String get equipmentTypeScale;

  /// No description provided for @equipmentTypeFilter.
  ///
  /// In de, this message translates to:
  /// **'Filter'**
  String get equipmentTypeFilter;

  /// No description provided for @equipmentTypeOther.
  ///
  /// In de, this message translates to:
  /// **'Sonstiges'**
  String get equipmentTypeOther;

  /// No description provided for @equipmentTaskClean.
  ///
  /// In de, this message translates to:
  /// **'Reinigen'**
  String get equipmentTaskClean;

  /// No description provided for @equipmentTaskBackflush.
  ///
  /// In de, this message translates to:
  /// **'Rückspülen'**
  String get equipmentTaskBackflush;

  /// No description provided for @equipmentTaskDescale.
  ///
  /// In de, this message translates to:
  /// **'Entkalken'**
  String get equipmentTaskDescale;

  /// No description provided for @equipmentSuggestTasks.
  ///
  /// In de, this message translates to:
  /// **'Wartungserinnerungen anlegen'**
  String get equipmentSuggestTasks;

  /// No description provided for @equipmentEveryDays.
  ///
  /// In de, this message translates to:
  /// **'{task} alle {days} Tage'**
  String equipmentEveryDays(String task, String days);

  /// No description provided for @equipmentUses.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =0{noch nicht benutzt} =1{1 Brühung} other{{count} Brühungen}}'**
  String equipmentUses(int count);

  /// No description provided for @equipmentDeleteTitle.
  ///
  /// In de, this message translates to:
  /// **'„{name}“ löschen?'**
  String equipmentDeleteTitle(String name);

  /// No description provided for @equipmentDeleteMessage.
  ///
  /// In de, this message translates to:
  /// **'Auch die Wartungserinnerungen werden gelöscht. Brühungen bleiben erhalten.'**
  String get equipmentDeleteMessage;

  /// No description provided for @equipmentDeleted.
  ///
  /// In de, this message translates to:
  /// **'Gerät gelöscht'**
  String get equipmentDeleted;

  /// No description provided for @equipmentTaskAdd.
  ///
  /// In de, this message translates to:
  /// **'Erinnerung hinzufügen'**
  String get equipmentTaskAdd;

  /// No description provided for @equipmentTaskTitle.
  ///
  /// In de, this message translates to:
  /// **'Aufgabe'**
  String get equipmentTaskTitle;

  /// No description provided for @equipmentTaskMenu.
  ///
  /// In de, this message translates to:
  /// **'Weitere Aktionen'**
  String get equipmentTaskMenu;

  /// No description provided for @equipmentIntervalDays.
  ///
  /// In de, this message translates to:
  /// **'Alle … Tage'**
  String get equipmentIntervalDays;

  /// No description provided for @equipmentIntervalBrews.
  ///
  /// In de, this message translates to:
  /// **'Alle … Brühungen'**
  String get equipmentIntervalBrews;

  /// No description provided for @equipmentIntervalHelper.
  ///
  /// In de, this message translates to:
  /// **'Eines von beiden reicht. Sind beide gesetzt, zählt, was zuerst erreicht ist.'**
  String get equipmentIntervalHelper;

  /// No description provided for @equipmentIntervalInvalid.
  ///
  /// In de, this message translates to:
  /// **'Bitte eine ganze Zahl eingeben'**
  String get equipmentIntervalInvalid;

  /// No description provided for @equipmentIntervalRequired.
  ///
  /// In de, this message translates to:
  /// **'Tage oder Brühungen angeben'**
  String get equipmentIntervalRequired;

  /// No description provided for @equipmentMarkDone.
  ///
  /// In de, this message translates to:
  /// **'Erledigt'**
  String get equipmentMarkDone;

  /// No description provided for @equipmentTaskDone.
  ///
  /// In de, this message translates to:
  /// **'„{task}“ erledigt, das Intervall beginnt neu'**
  String equipmentTaskDone(String task);

  /// No description provided for @equipmentLastDone.
  ///
  /// In de, this message translates to:
  /// **'zuletzt {date}'**
  String equipmentLastDone(String date);

  /// No description provided for @equipmentDue.
  ///
  /// In de, this message translates to:
  /// **'Jetzt fällig'**
  String get equipmentDue;

  /// No description provided for @equipmentDueInDays.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{in 1 Tag} other{in {count} Tagen}}'**
  String equipmentDueInDays(int count);

  /// No description provided for @equipmentDueInBrews.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{nach 1 Brühung} other{nach {count} Brühungen}}'**
  String equipmentDueInBrews(int count);

  /// No description provided for @equipmentHint.
  ///
  /// In de, this message translates to:
  /// **'Wartung fällig: {items}'**
  String equipmentHint(String items);

  /// No description provided for @equipmentUsed.
  ///
  /// In de, this message translates to:
  /// **'Verwendete Geräte'**
  String get equipmentUsed;

  /// No description provided for @insightsPeriodWeek.
  ///
  /// In de, this message translates to:
  /// **'7 Tage'**
  String get insightsPeriodWeek;

  /// No description provided for @insightsPeriodMonth.
  ///
  /// In de, this message translates to:
  /// **'30 Tage'**
  String get insightsPeriodMonth;

  /// No description provided for @insightsPeriodYear.
  ///
  /// In de, this message translates to:
  /// **'1 Jahr'**
  String get insightsPeriodYear;

  /// No description provided for @insightsPeriodAll.
  ///
  /// In de, this message translates to:
  /// **'Gesamt'**
  String get insightsPeriodAll;

  /// No description provided for @insightsUnknown.
  ///
  /// In de, this message translates to:
  /// **'Unbekannt'**
  String get insightsUnknown;

  /// Zwölf Monatskürzel, durch Komma getrennt (Achsenbeschriftung).
  ///
  /// In de, this message translates to:
  /// **'Jan,Feb,Mär,Apr,Mai,Jun,Jul,Aug,Sep,Okt,Nov,Dez'**
  String get insightsMonthsShort;

  /// Kurzes Datum auf der Diagrammachse.
  ///
  /// In de, this message translates to:
  /// **'{day}.{month}.'**
  String insightsDayLabel(String day, String month);

  /// No description provided for @insightsTitle.
  ///
  /// In de, this message translates to:
  /// **'Einblicke'**
  String get insightsTitle;

  /// No description provided for @insightsEmptyTitle.
  ///
  /// In de, this message translates to:
  /// **'Noch keine Daten'**
  String get insightsEmptyTitle;

  /// No description provided for @insightsEmptyMessage.
  ///
  /// In de, this message translates to:
  /// **'Statistiken erscheinen, sobald Brühungen geloggt sind.'**
  String get insightsEmptyMessage;

  /// No description provided for @insightsKpiBrews.
  ///
  /// In de, this message translates to:
  /// **'Brühungen'**
  String get insightsKpiBrews;

  /// No description provided for @insightsKpiBrewsSub.
  ///
  /// In de, this message translates to:
  /// **'Ø {avg} / Tag'**
  String insightsKpiBrewsSub(String avg);

  /// No description provided for @insightsKpiConsumption.
  ///
  /// In de, this message translates to:
  /// **'Verbrauch'**
  String get insightsKpiConsumption;

  /// No description provided for @insightsKpiConsumptionSub.
  ///
  /// In de, this message translates to:
  /// **'{grams} g / Tasse'**
  String insightsKpiConsumptionSub(String grams);

  /// No description provided for @insightsKpiCost.
  ///
  /// In de, this message translates to:
  /// **'Kaffeekosten'**
  String get insightsKpiCost;

  /// No description provided for @insightsKpiCostSub.
  ///
  /// In de, this message translates to:
  /// **'Ø {avg} / Tasse · Käufe {spend}'**
  String insightsKpiCostSub(String avg, String spend);

  /// No description provided for @insightsKpiTopMethod.
  ///
  /// In de, this message translates to:
  /// **'Top-Methode'**
  String get insightsKpiTopMethod;

  /// No description provided for @insightsKpiTopMethodSub.
  ///
  /// In de, this message translates to:
  /// **'{percent} % · Ø {rating} ★'**
  String insightsKpiTopMethodSub(String percent, String rating);

  /// No description provided for @insightsKpiTopMethodSubNone.
  ///
  /// In de, this message translates to:
  /// **'Ø {rating} ★'**
  String insightsKpiTopMethodSubNone(String rating);

  /// No description provided for @insightsChartHistory.
  ///
  /// In de, this message translates to:
  /// **'Verlauf'**
  String get insightsChartHistory;

  /// No description provided for @insightsMetricCups.
  ///
  /// In de, this message translates to:
  /// **'Tassen'**
  String get insightsMetricCups;

  /// No description provided for @insightsMetricGrams.
  ///
  /// In de, this message translates to:
  /// **'Gramm'**
  String get insightsMetricGrams;

  /// No description provided for @insightsMetricRating.
  ///
  /// In de, this message translates to:
  /// **'Ø ★'**
  String get insightsMetricRating;

  /// No description provided for @insightsTooltipCups.
  ///
  /// In de, this message translates to:
  /// **'{value} Tassen'**
  String insightsTooltipCups(String value);

  /// No description provided for @insightsChartOrigins.
  ///
  /// In de, this message translates to:
  /// **'Herkunftsländer'**
  String get insightsChartOrigins;

  /// No description provided for @insightsChartMethods.
  ///
  /// In de, this message translates to:
  /// **'Zubereitungsarten'**
  String get insightsChartMethods;

  /// No description provided for @insightsChartAromas.
  ///
  /// In de, this message translates to:
  /// **'Aromen-Tag-Cloud'**
  String get insightsChartAromas;

  /// No description provided for @insightsChartTopCoffees.
  ///
  /// In de, this message translates to:
  /// **'Top-Sorten'**
  String get insightsChartTopCoffees;

  /// No description provided for @insightsChartSweetSpot.
  ///
  /// In de, this message translates to:
  /// **'Sweet-Spot'**
  String get insightsChartSweetSpot;

  /// No description provided for @insightsSweetSpotEmpty.
  ///
  /// In de, this message translates to:
  /// **'Bewerte Brühungen, um die besten Parameter je Sorte zu sehen.'**
  String get insightsSweetSpotEmpty;

  /// No description provided for @insightsSweetSpotCoffee.
  ///
  /// In de, this message translates to:
  /// **'Sorte'**
  String get insightsSweetSpotCoffee;

  /// No description provided for @insightsSweetSpotBasedOn.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{Basierend auf der bestbewerteten Brühung (Ø {rating} ★)} other{Basierend auf den {count} bestbewerteten Brühungen (Ø {rating} ★)}}'**
  String insightsSweetSpotBasedOn(int count, String rating);

  /// No description provided for @insightsSweetSpotTemp.
  ///
  /// In de, this message translates to:
  /// **'Temperatur'**
  String get insightsSweetSpotTemp;

  /// No description provided for @insightsSweetSpotRatio.
  ///
  /// In de, this message translates to:
  /// **'Ratio'**
  String get insightsSweetSpotRatio;

  /// No description provided for @insightsSweetSpotGrind.
  ///
  /// In de, this message translates to:
  /// **'Mahlgrad'**
  String get insightsSweetSpotGrind;

  /// No description provided for @insightsSweetSpotMethod.
  ///
  /// In de, this message translates to:
  /// **'Methode'**
  String get insightsSweetSpotMethod;

  /// No description provided for @insightsSweetSpotGrinder.
  ///
  /// In de, this message translates to:
  /// **'Mühle: {grinder}'**
  String insightsSweetSpotGrinder(String grinder);

  /// No description provided for @insightsNoData.
  ///
  /// In de, this message translates to:
  /// **'Keine Daten'**
  String get insightsNoData;

  /// No description provided for @insightsOther.
  ///
  /// In de, this message translates to:
  /// **'Sonstige'**
  String get insightsOther;

  /// No description provided for @insightsAromasEmpty.
  ///
  /// In de, this message translates to:
  /// **'Noch keine Geschmacksnoten bei den gebrühten Kaffees hinterlegt.'**
  String get insightsAromasEmpty;

  /// No description provided for @insightsBrewedTimes.
  ///
  /// In de, this message translates to:
  /// **'{count}× gebrüht'**
  String insightsBrewedTimes(int count);

  /// No description provided for @insightsRankingEmpty.
  ///
  /// In de, this message translates to:
  /// **'Noch keine bewerteten Brühungen im Zeitraum.'**
  String get insightsRankingEmpty;

  /// No description provided for @insightsRatedBrews.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{1 bewertete Brühung} other{{count} bewertete Brühungen}}'**
  String insightsRatedBrews(int count);

  /// No description provided for @loginPassword.
  ///
  /// In de, this message translates to:
  /// **'Passwort'**
  String get loginPassword;

  /// No description provided for @loginSubmit.
  ///
  /// In de, this message translates to:
  /// **'Anmelden'**
  String get loginSubmit;

  /// No description provided for @loginLogout.
  ///
  /// In de, this message translates to:
  /// **'Abmelden'**
  String get loginLogout;

  /// No description provided for @loginWrongPassword.
  ///
  /// In de, this message translates to:
  /// **'Das Passwort stimmt nicht.'**
  String get loginWrongPassword;

  /// No description provided for @loginTooManyAttempts.
  ///
  /// In de, this message translates to:
  /// **'Zu viele Versuche. Bitte warte eine Minute.'**
  String get loginTooManyAttempts;

  /// No description provided for @loginFailed.
  ///
  /// In de, this message translates to:
  /// **'Der Server ist nicht erreichbar.'**
  String get loginFailed;

  /// No description provided for @loginShowPassword.
  ///
  /// In de, this message translates to:
  /// **'Passwort anzeigen'**
  String get loginShowPassword;

  /// No description provided for @loginHidePassword.
  ///
  /// In de, this message translates to:
  /// **'Passwort verbergen'**
  String get loginHidePassword;

  /// No description provided for @recipesTitle.
  ///
  /// In de, this message translates to:
  /// **'Rechner & Rezepte'**
  String get recipesTitle;

  /// No description provided for @recipesNewCustom.
  ///
  /// In de, this message translates to:
  /// **'Eigenes Rezept'**
  String get recipesNewCustom;

  /// No description provided for @recipesNewShort.
  ///
  /// In de, this message translates to:
  /// **'Neu'**
  String get recipesNewShort;

  /// No description provided for @recipesLibrary.
  ///
  /// In de, this message translates to:
  /// **'Rezept-Bibliothek'**
  String get recipesLibrary;

  /// No description provided for @recipesCalculator.
  ///
  /// In de, this message translates to:
  /// **'Brüh-Rechner'**
  String get recipesCalculator;

  /// No description provided for @recipesFilter.
  ///
  /// In de, this message translates to:
  /// **'Filter'**
  String get recipesFilter;

  /// No description provided for @recipesEspresso.
  ///
  /// In de, this message translates to:
  /// **'Espresso'**
  String get recipesEspresso;

  /// No description provided for @recipesCoffeeAmount.
  ///
  /// In de, this message translates to:
  /// **'Kaffeemenge'**
  String get recipesCoffeeAmount;

  /// No description provided for @recipesBrewRatio.
  ///
  /// In de, this message translates to:
  /// **'Brühverhältnis'**
  String get recipesBrewRatio;

  /// No description provided for @recipesYield.
  ///
  /// In de, this message translates to:
  /// **'Ertrag'**
  String get recipesYield;

  /// No description provided for @recipesWater.
  ///
  /// In de, this message translates to:
  /// **'Wasser'**
  String get recipesWater;

  /// No description provided for @recipesCoffee.
  ///
  /// In de, this message translates to:
  /// **'Kaffee'**
  String get recipesCoffee;

  /// No description provided for @recipesBloomWater.
  ///
  /// In de, this message translates to:
  /// **'Bloom-Wasser'**
  String get recipesBloomWater;

  /// No description provided for @recipesBloomHint.
  ///
  /// In de, this message translates to:
  /// **'3 × Dosis'**
  String get recipesBloomHint;

  /// No description provided for @recipesScaleRecipe.
  ///
  /// In de, this message translates to:
  /// **'Rezept skalieren'**
  String get recipesScaleRecipe;

  /// No description provided for @recipesFreeMode.
  ///
  /// In de, this message translates to:
  /// **'Freier Modus'**
  String get recipesFreeMode;

  /// No description provided for @recipesBrewWithValues.
  ///
  /// In de, this message translates to:
  /// **'Mit diesen Werten brühen'**
  String get recipesBrewWithValues;

  /// No description provided for @recipesBrew.
  ///
  /// In de, this message translates to:
  /// **'Brühen'**
  String get recipesBrew;

  /// No description provided for @recipesEmptyTitle.
  ///
  /// In de, this message translates to:
  /// **'Keine Rezepte'**
  String get recipesEmptyTitle;

  /// No description provided for @recipesEmptyMessage.
  ///
  /// In de, this message translates to:
  /// **'Preset-Rezepte lassen sich in den Einstellungen wiederherstellen.'**
  String get recipesEmptyMessage;

  /// No description provided for @recipesDeleteConfirm.
  ///
  /// In de, this message translates to:
  /// **'„{name}“ löschen?'**
  String recipesDeleteConfirm(String name);

  /// No description provided for @recipesDeleted.
  ///
  /// In de, this message translates to:
  /// **'Rezept gelöscht'**
  String get recipesDeleted;

  /// No description provided for @recipesAuthorOwn.
  ///
  /// In de, this message translates to:
  /// **'Eigene'**
  String get recipesAuthorOwn;

  /// No description provided for @recipesPreset.
  ///
  /// In de, this message translates to:
  /// **'Preset'**
  String get recipesPreset;

  /// No description provided for @recipesActions.
  ///
  /// In de, this message translates to:
  /// **'Aktionen'**
  String get recipesActions;

  /// No description provided for @recipesDuplicate.
  ///
  /// In de, this message translates to:
  /// **'Duplizieren & anpassen'**
  String get recipesDuplicate;

  /// No description provided for @recipesPhaseCount.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{1 Phase} other{{count} Phasen}}'**
  String recipesPhaseCount(int count);

  /// No description provided for @recipesCopyName.
  ///
  /// In de, this message translates to:
  /// **'{name} (Kopie)'**
  String recipesCopyName(String name);

  /// No description provided for @recipesDefaultPhaseTitle.
  ///
  /// In de, this message translates to:
  /// **'Phase {step}'**
  String recipesDefaultPhaseTitle(String step);

  /// No description provided for @recipesDefaultBloomTitle.
  ///
  /// In de, this message translates to:
  /// **'Blooming'**
  String get recipesDefaultBloomTitle;

  /// No description provided for @recipesDefaultBloomHint.
  ///
  /// In de, this message translates to:
  /// **'Gleichmäßig benetzen'**
  String get recipesDefaultBloomHint;

  /// No description provided for @recipesDefaultPourTitle.
  ///
  /// In de, this message translates to:
  /// **'Aufguss'**
  String get recipesDefaultPourTitle;

  /// No description provided for @recipesDefaultPourHint.
  ///
  /// In de, this message translates to:
  /// **'Kreisend aufgießen'**
  String get recipesDefaultPourHint;

  /// No description provided for @recipesDefaultDrawdownTitle.
  ///
  /// In de, this message translates to:
  /// **'Drawdown'**
  String get recipesDefaultDrawdownTitle;

  /// No description provided for @recipesDefaultDrawdownHint.
  ///
  /// In de, this message translates to:
  /// **'Abtropfen lassen'**
  String get recipesDefaultDrawdownHint;

  /// No description provided for @recipesSaved.
  ///
  /// In de, this message translates to:
  /// **'Rezept „{name}“ gespeichert'**
  String recipesSaved(String name);

  /// No description provided for @recipesEditTitle.
  ///
  /// In de, this message translates to:
  /// **'Rezept bearbeiten'**
  String get recipesEditTitle;

  /// No description provided for @recipesNewTitle.
  ///
  /// In de, this message translates to:
  /// **'Neues Rezept'**
  String get recipesNewTitle;

  /// No description provided for @recipesSectionGeneral.
  ///
  /// In de, this message translates to:
  /// **'Allgemein'**
  String get recipesSectionGeneral;

  /// No description provided for @recipesNameLabel.
  ///
  /// In de, this message translates to:
  /// **'Name *'**
  String get recipesNameLabel;

  /// No description provided for @recipesNameRequired.
  ///
  /// In de, this message translates to:
  /// **'Bitte einen Namen angeben'**
  String get recipesNameRequired;

  /// No description provided for @recipesAuthor.
  ///
  /// In de, this message translates to:
  /// **'Autor'**
  String get recipesAuthor;

  /// No description provided for @recipesMethod.
  ///
  /// In de, this message translates to:
  /// **'Methode'**
  String get recipesMethod;

  /// No description provided for @recipesDose.
  ///
  /// In de, this message translates to:
  /// **'Dosis'**
  String get recipesDose;

  /// No description provided for @recipesRatioLabel.
  ///
  /// In de, this message translates to:
  /// **'Ratio 1:'**
  String get recipesRatioLabel;

  /// No description provided for @recipesTemp.
  ///
  /// In de, this message translates to:
  /// **'Temp.'**
  String get recipesTemp;

  /// No description provided for @recipesDescription.
  ///
  /// In de, this message translates to:
  /// **'Beschreibung'**
  String get recipesDescription;

  /// No description provided for @recipesPhases.
  ///
  /// In de, this message translates to:
  /// **'Phasen'**
  String get recipesPhases;

  /// No description provided for @recipesScaleWater.
  ///
  /// In de, this message translates to:
  /// **'Wassermengen auf {target} g skalieren'**
  String recipesScaleWater(String target);

  /// No description provided for @recipesPhaseTitle.
  ///
  /// In de, this message translates to:
  /// **'Titel'**
  String get recipesPhaseTitle;

  /// No description provided for @recipesMoveUp.
  ///
  /// In de, this message translates to:
  /// **'Nach oben'**
  String get recipesMoveUp;

  /// No description provided for @recipesMoveDown.
  ///
  /// In de, this message translates to:
  /// **'Nach unten'**
  String get recipesMoveDown;

  /// No description provided for @recipesRemovePhase.
  ///
  /// In de, this message translates to:
  /// **'Phase entfernen'**
  String get recipesRemovePhase;

  /// No description provided for @recipesWaterAdd.
  ///
  /// In de, this message translates to:
  /// **'+ Wasser'**
  String get recipesWaterAdd;

  /// No description provided for @recipesDuration.
  ///
  /// In de, this message translates to:
  /// **'Dauer'**
  String get recipesDuration;

  /// No description provided for @recipesPourHint.
  ///
  /// In de, this message translates to:
  /// **'Gieß-Hinweis'**
  String get recipesPourHint;

  /// No description provided for @recipesAddPhase.
  ///
  /// In de, this message translates to:
  /// **'Phase hinzufügen'**
  String get recipesAddPhase;

  /// No description provided for @shareAction.
  ///
  /// In de, this message translates to:
  /// **'Teilen'**
  String get shareAction;

  /// No description provided for @shareTitle.
  ///
  /// In de, this message translates to:
  /// **'„{name}“ teilen'**
  String shareTitle(String name);

  /// No description provided for @shareQr.
  ///
  /// In de, this message translates to:
  /// **'QR-Code mit dem Rezept'**
  String get shareQr;

  /// No description provided for @shareQrTooLong.
  ///
  /// In de, this message translates to:
  /// **'Für einen QR-Code ist das Rezept zu lang. Der Link funktioniert trotzdem.'**
  String get shareQrTooLong;

  /// No description provided for @shareCopyLink.
  ///
  /// In de, this message translates to:
  /// **'Link kopieren'**
  String get shareCopyLink;

  /// No description provided for @shareLinkCopied.
  ///
  /// In de, this message translates to:
  /// **'Link kopiert'**
  String get shareLinkCopied;

  /// No description provided for @shareLinkHint.
  ///
  /// In de, this message translates to:
  /// **'Das Rezept steckt im Link. In einer anderen BrewList lässt er sich unter „Rezepte importieren“ einfügen.'**
  String get shareLinkHint;

  /// No description provided for @shareSchema.
  ///
  /// In de, this message translates to:
  /// **'Rezept-Apps (schema.org)'**
  String get shareSchema;

  /// No description provided for @shareSchemaHint.
  ///
  /// In de, this message translates to:
  /// **'JSON für Mealie, Nextcloud Cookbook, Tandoor und andere'**
  String get shareSchemaHint;

  /// No description provided for @shareTandoor.
  ///
  /// In de, this message translates to:
  /// **'Tandoor-Export'**
  String get shareTandoor;

  /// No description provided for @shareTandoorHint.
  ///
  /// In de, this message translates to:
  /// **'ZIP für den Datei-Import von Tandoor'**
  String get shareTandoorHint;

  /// No description provided for @shareBrewList.
  ///
  /// In de, this message translates to:
  /// **'BrewList-Datei'**
  String get shareBrewList;

  /// No description provided for @shareBrewListHint.
  ///
  /// In de, this message translates to:
  /// **'Zum Aufheben oder für eine andere BrewList'**
  String get shareBrewListHint;

  /// No description provided for @importTitle.
  ///
  /// In de, this message translates to:
  /// **'Rezepte importieren'**
  String get importTitle;

  /// No description provided for @importHint.
  ///
  /// In de, this message translates to:
  /// **'Aus BrewList, Tandoor, Mealie, Nextcloud Cookbook oder dem Quelltext einer Rezeptseite.'**
  String get importHint;

  /// No description provided for @importPaste.
  ///
  /// In de, this message translates to:
  /// **'BrewList-Link, JSON oder HTML einfügen'**
  String get importPaste;

  /// No description provided for @importChooseFile.
  ///
  /// In de, this message translates to:
  /// **'Datei wählen (JSON, HTML, ZIP)'**
  String get importChooseFile;

  /// No description provided for @importPreview.
  ///
  /// In de, this message translates to:
  /// **'Vorschau'**
  String get importPreview;

  /// No description provided for @importSave.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{Rezept übernehmen} other{{count} Rezepte übernehmen}}'**
  String importSave(int count);

  /// No description provided for @importDone.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{Rezept übernommen} other{{count} Rezepte übernommen}}'**
  String importDone(int count);

  /// No description provided for @importNothingFound.
  ///
  /// In de, this message translates to:
  /// **'Darin wurde kein lesbares Rezept gefunden.'**
  String get importNothingFound;

  /// No description provided for @importWarnDose.
  ///
  /// In de, this message translates to:
  /// **'Keine Kaffeemenge gefunden, 15 g angenommen'**
  String get importWarnDose;

  /// No description provided for @importWarnWater.
  ///
  /// In de, this message translates to:
  /// **'Keine Wassermenge gefunden'**
  String get importWarnWater;

  /// No description provided for @importWarnTimes.
  ///
  /// In de, this message translates to:
  /// **'Schritte ohne Zeitangabe haben 30 s bekommen'**
  String get importWarnTimes;

  /// No description provided for @importWarnMethod.
  ///
  /// In de, this message translates to:
  /// **'Methode nicht erkannt'**
  String get importWarnMethod;

  /// No description provided for @roastersAdd.
  ///
  /// In de, this message translates to:
  /// **'Rösterei hinzufügen'**
  String get roastersAdd;

  /// No description provided for @roastersTitle.
  ///
  /// In de, this message translates to:
  /// **'Röstereien & Herkunft'**
  String get roastersTitle;

  /// No description provided for @roastersRoaster.
  ///
  /// In de, this message translates to:
  /// **'Rösterei'**
  String get roastersRoaster;

  /// No description provided for @roastersSelectPrompt.
  ///
  /// In de, this message translates to:
  /// **'Rösterei wählen'**
  String get roastersSelectPrompt;

  /// No description provided for @roastersTabMap.
  ///
  /// In de, this message translates to:
  /// **'Karte'**
  String get roastersTabMap;

  /// No description provided for @roastersTabList.
  ///
  /// In de, this message translates to:
  /// **'Liste'**
  String get roastersTabList;

  /// No description provided for @roastersSearchHint.
  ///
  /// In de, this message translates to:
  /// **'Rösterei oder Stadt suchen…'**
  String get roastersSearchHint;

  /// No description provided for @roastersShowDistance.
  ///
  /// In de, this message translates to:
  /// **'Entfernung anzeigen'**
  String get roastersShowDistance;

  /// No description provided for @roastersEmpty.
  ///
  /// In de, this message translates to:
  /// **'Keine Röstereien'**
  String get roastersEmpty;

  /// No description provided for @roastersNotFound.
  ///
  /// In de, this message translates to:
  /// **'Rösterei nicht gefunden'**
  String get roastersNotFound;

  /// No description provided for @roastersDeleteConfirmTitle.
  ///
  /// In de, this message translates to:
  /// **'„{name}“ löschen?'**
  String roastersDeleteConfirmTitle(String name);

  /// No description provided for @roastersDeleteConfirmMessage.
  ///
  /// In de, this message translates to:
  /// **'Verknüpfte Kaffees bleiben erhalten.'**
  String get roastersDeleteConfirmMessage;

  /// No description provided for @roastersDeleted.
  ///
  /// In de, this message translates to:
  /// **'Rösterei gelöscht'**
  String get roastersDeleted;

  /// No description provided for @roastersLocationUnknown.
  ///
  /// In de, this message translates to:
  /// **'Ort unbekannt'**
  String get roastersLocationUnknown;

  /// No description provided for @roastersPhilosophy.
  ///
  /// In de, this message translates to:
  /// **'Philosophie'**
  String get roastersPhilosophy;

  /// No description provided for @roastersMyCoffees.
  ///
  /// In de, this message translates to:
  /// **'Meine Kaffees ({count})'**
  String roastersMyCoffees(String count);

  /// No description provided for @roastersNoCoffees.
  ///
  /// In de, this message translates to:
  /// **'Noch keine Kaffees dieser Rösterei.'**
  String get roastersNoCoffees;

  /// No description provided for @roastersFilterBeans.
  ///
  /// In de, this message translates to:
  /// **'Bohnen dieser Rösterei filtern'**
  String get roastersFilterBeans;

  /// No description provided for @roastersEditTitle.
  ///
  /// In de, this message translates to:
  /// **'Rösterei bearbeiten'**
  String get roastersEditTitle;

  /// No description provided for @roastersSaved.
  ///
  /// In de, this message translates to:
  /// **'Rösterei „{name}“ gespeichert'**
  String roastersSaved(String name);

  /// No description provided for @roastersNameLabel.
  ///
  /// In de, this message translates to:
  /// **'Name *'**
  String get roastersNameLabel;

  /// No description provided for @roastersNameRequired.
  ///
  /// In de, this message translates to:
  /// **'Bitte einen Namen angeben'**
  String get roastersNameRequired;

  /// No description provided for @roastersCity.
  ///
  /// In de, this message translates to:
  /// **'Stadt'**
  String get roastersCity;

  /// No description provided for @roastersCountry.
  ///
  /// In de, this message translates to:
  /// **'Land'**
  String get roastersCountry;

  /// No description provided for @roastersFocus.
  ///
  /// In de, this message translates to:
  /// **'Fokus'**
  String get roastersFocus;

  /// No description provided for @roastersFocusHint.
  ///
  /// In de, this message translates to:
  /// **'z. B. Spezialisiert auf helle Röstungen'**
  String get roastersFocusHint;

  /// No description provided for @roastersWebsite.
  ///
  /// In de, this message translates to:
  /// **'Website'**
  String get roastersWebsite;

  /// No description provided for @roastersSectionLocation.
  ///
  /// In de, this message translates to:
  /// **'Standort'**
  String get roastersSectionLocation;

  /// No description provided for @roastersMapHint.
  ///
  /// In de, this message translates to:
  /// **'Auf die Karte tippen, um die Koordinaten zu setzen.'**
  String get roastersMapHint;

  /// No description provided for @roastersLatitude.
  ///
  /// In de, this message translates to:
  /// **'Breitengrad'**
  String get roastersLatitude;

  /// No description provided for @roastersLongitude.
  ///
  /// In de, this message translates to:
  /// **'Längengrad'**
  String get roastersLongitude;

  /// No description provided for @roastersSectionPhoto.
  ///
  /// In de, this message translates to:
  /// **'Foto'**
  String get roastersSectionPhoto;

  /// No description provided for @roastersPickPhoto.
  ///
  /// In de, this message translates to:
  /// **'Foto auswählen'**
  String get roastersPickPhoto;

  /// No description provided for @roastersReplacePhoto.
  ///
  /// In de, this message translates to:
  /// **'Foto ersetzen'**
  String get roastersReplacePhoto;

  /// No description provided for @roastersMapAttribution.
  ///
  /// In de, this message translates to:
  /// **'© OpenStreetMap-Mitwirkende'**
  String get roastersMapAttribution;

  /// No description provided for @roastersZoomIn.
  ///
  /// In de, this message translates to:
  /// **'Vergrößern'**
  String get roastersZoomIn;

  /// No description provided for @roastersZoomOut.
  ///
  /// In de, this message translates to:
  /// **'Verkleinern'**
  String get roastersZoomOut;

  /// No description provided for @settingsTitle.
  ///
  /// In de, this message translates to:
  /// **'Einstellungen'**
  String get settingsTitle;

  /// No description provided for @settingsShoppingTitle.
  ///
  /// In de, this message translates to:
  /// **'Einkaufsliste'**
  String get settingsShoppingTitle;

  /// No description provided for @settingsShoppingSubtitle.
  ///
  /// In de, this message translates to:
  /// **'Zum Nachbestellen markierte Kaffees'**
  String get settingsShoppingSubtitle;

  /// No description provided for @settingsShoppingAddTitle.
  ///
  /// In de, this message translates to:
  /// **'Zur Einkaufsliste'**
  String get settingsShoppingAddTitle;

  /// No description provided for @settingsShoppingCoffeeLabel.
  ///
  /// In de, this message translates to:
  /// **'Kaffee *'**
  String get settingsShoppingCoffeeLabel;

  /// No description provided for @settingsShoppingRoasterLabel.
  ///
  /// In de, this message translates to:
  /// **'Rösterei'**
  String get settingsShoppingRoasterLabel;

  /// No description provided for @settingsShoppingBagSizeLabel.
  ///
  /// In de, this message translates to:
  /// **'Packungsgröße'**
  String get settingsShoppingBagSizeLabel;

  /// No description provided for @settingsToStockTitle.
  ///
  /// In de, this message translates to:
  /// **'„{name}“ in den Vorrat'**
  String settingsToStockTitle(String name);

  /// No description provided for @settingsToStockMessage.
  ///
  /// In de, this message translates to:
  /// **'Neue Packung mit {grams} g als „Vorrat“ anlegen.'**
  String settingsToStockMessage(String grams);

  /// No description provided for @settingsToStockPriceLabel.
  ///
  /// In de, this message translates to:
  /// **'Preis (optional)'**
  String get settingsToStockPriceLabel;

  /// No description provided for @settingsToStockConfirm.
  ///
  /// In de, this message translates to:
  /// **'Übernehmen'**
  String get settingsToStockConfirm;

  /// No description provided for @settingsToStockDone.
  ///
  /// In de, this message translates to:
  /// **'„{name}“ als Vorrat angelegt'**
  String settingsToStockDone(String name);

  /// No description provided for @settingsShoppingEmpty.
  ///
  /// In de, this message translates to:
  /// **'Die Einkaufsliste ist leer. Aufgebrauchte Packungen lassen sich im Regal mit „Nachbestellen“ hinzufügen.'**
  String get settingsShoppingEmpty;

  /// No description provided for @settingsShoppingToStockTooltip.
  ///
  /// In de, this message translates to:
  /// **'Als neuen Bestand übernehmen'**
  String get settingsShoppingToStockTooltip;

  /// No description provided for @settingsShoppingAddButton.
  ///
  /// In de, this message translates to:
  /// **'Eintrag hinzufügen'**
  String get settingsShoppingAddButton;

  /// No description provided for @settingsEquipmentTitle.
  ///
  /// In de, this message translates to:
  /// **'Equipment & Quellen'**
  String get settingsEquipmentTitle;

  /// No description provided for @settingsEquipmentSubtitle.
  ///
  /// In de, this message translates to:
  /// **'Standardwerte für neue Brühungen, gelten auf allen Geräten'**
  String get settingsEquipmentSubtitle;

  /// No description provided for @settingsSaved.
  ///
  /// In de, this message translates to:
  /// **'Einstellungen gespeichert'**
  String get settingsSaved;

  /// No description provided for @settingsDefaultGrinder.
  ///
  /// In de, this message translates to:
  /// **'Standard-Mühle'**
  String get settingsDefaultGrinder;

  /// No description provided for @settingsDefaultGrinderHint.
  ///
  /// In de, this message translates to:
  /// **'z. B. Comandante C40'**
  String get settingsDefaultGrinderHint;

  /// No description provided for @settingsDefaultMethod.
  ///
  /// In de, this message translates to:
  /// **'Standard-Methode'**
  String get settingsDefaultMethod;

  /// No description provided for @settingsDose.
  ///
  /// In de, this message translates to:
  /// **'Dosis'**
  String get settingsDose;

  /// No description provided for @settingsRatio.
  ///
  /// In de, this message translates to:
  /// **'Ratio 1:'**
  String get settingsRatio;

  /// No description provided for @settingsTemp.
  ///
  /// In de, this message translates to:
  /// **'Temp.'**
  String get settingsTemp;

  /// No description provided for @settingsDataSources.
  ///
  /// In de, this message translates to:
  /// **'Datenquellen'**
  String get settingsDataSources;

  /// No description provided for @settingsServerUrl.
  ///
  /// In de, this message translates to:
  /// **'PocketBase-URL'**
  String get settingsServerUrl;

  /// No description provided for @settingsServerUrlHint.
  ///
  /// In de, this message translates to:
  /// **'leer = {origin}'**
  String settingsServerUrlHint(String origin);

  /// No description provided for @settingsServerUrlHelper.
  ///
  /// In de, this message translates to:
  /// **'Gilt nur für dieses Gerät. Leer lassen, wenn die App über Nginx ausgeliefert wird.'**
  String get settingsServerUrlHelper;

  /// No description provided for @settingsExternalApi.
  ///
  /// In de, this message translates to:
  /// **'Externe Kaffee-API (optional)'**
  String get settingsExternalApi;

  /// {q} wird als Literal „{q}“ übergeben.
  ///
  /// In de, this message translates to:
  /// **'https://…/coffees?search={q}'**
  String settingsExternalApiHint(String q);

  /// {q} wird als Literal „{q}“ übergeben.
  ///
  /// In de, this message translates to:
  /// **'{q} = Suchbegriff. Ohne URL wird die lokale Liste genutzt.'**
  String settingsExternalApiHelper(String q);

  /// No description provided for @settingsTiles.
  ///
  /// In de, this message translates to:
  /// **'Karten-Kacheln'**
  String get settingsTiles;

  /// No description provided for @settingsTilesHelper.
  ///
  /// In de, this message translates to:
  /// **'Standard: OpenStreetMap'**
  String get settingsTilesHelper;

  /// No description provided for @settingsLanguageTitle.
  ///
  /// In de, this message translates to:
  /// **'Sprache / Language'**
  String get settingsLanguageTitle;

  /// No description provided for @settingsLanguageSubtitle.
  ///
  /// In de, this message translates to:
  /// **'Sprache und Darstellung der Oberfläche'**
  String get settingsLanguageSubtitle;

  /// No description provided for @settingsLanguageLabel.
  ///
  /// In de, this message translates to:
  /// **'Sprache'**
  String get settingsLanguageLabel;

  /// No description provided for @settingsLanguageSystem.
  ///
  /// In de, this message translates to:
  /// **'System ({language})'**
  String settingsLanguageSystem(String language);

  /// No description provided for @settingsExportTitle.
  ///
  /// In de, this message translates to:
  /// **'Daten-Export'**
  String get settingsExportTitle;

  /// No description provided for @settingsExportSubtitle.
  ///
  /// In de, this message translates to:
  /// **'Backup und Tabellen für Excel/Calc'**
  String get settingsExportSubtitle;

  /// Teil des Dateinamens, nur ASCII ohne Leerzeichen.
  ///
  /// In de, this message translates to:
  /// **'bruehungen'**
  String get settingsExportFileBrews;

  /// Teil des Dateinamens, nur ASCII ohne Leerzeichen.
  ///
  /// In de, this message translates to:
  /// **'kaffees'**
  String get settingsExportFileCoffees;

  /// No description provided for @settingsExportFailed.
  ///
  /// In de, this message translates to:
  /// **'Export fehlgeschlagen: {error}'**
  String settingsExportFailed(String error);

  /// No description provided for @settingsPresetsComplete.
  ///
  /// In de, this message translates to:
  /// **'Alle Preset-Rezepte sind vorhanden'**
  String get settingsPresetsComplete;

  /// No description provided for @settingsPresetsRestored.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{1 Preset-Rezept wiederhergestellt} other{{count} Preset-Rezepte wiederhergestellt}}'**
  String settingsPresetsRestored(int count);

  /// No description provided for @settingsDemoConfirmTitle.
  ///
  /// In de, this message translates to:
  /// **'Demo-Daten laden?'**
  String get settingsDemoConfirmTitle;

  /// No description provided for @settingsDemoConfirmMessage.
  ///
  /// In de, this message translates to:
  /// **'Legt 6 Beispiel-Kaffees und 40 Brühungen an. Sie lassen sich danach einzeln löschen.'**
  String get settingsDemoConfirmMessage;

  /// No description provided for @settingsDemoConfirmOk.
  ///
  /// In de, this message translates to:
  /// **'Laden'**
  String get settingsDemoConfirmOk;

  /// No description provided for @settingsDemoLoading.
  ///
  /// In de, this message translates to:
  /// **'Demo-Daten werden angelegt…'**
  String get settingsDemoLoading;

  /// No description provided for @settingsDemoDone.
  ///
  /// In de, this message translates to:
  /// **'Demo-Daten angelegt'**
  String get settingsDemoDone;

  /// No description provided for @settingsExportBrews.
  ///
  /// In de, this message translates to:
  /// **'Brühungen (.csv)'**
  String get settingsExportBrews;

  /// No description provided for @settingsExportCoffees.
  ///
  /// In de, this message translates to:
  /// **'Kaffees (.csv)'**
  String get settingsExportCoffees;

  /// No description provided for @settingsExportCsvHint.
  ///
  /// In de, this message translates to:
  /// **'CSV: UTF-8 mit BOM, Semikolon und Dezimalkomma – öffnet direkt in Excel.'**
  String get settingsExportCsvHint;

  /// No description provided for @settingsRestorePresets.
  ///
  /// In de, this message translates to:
  /// **'Preset-Rezepte wiederherstellen'**
  String get settingsRestorePresets;

  /// No description provided for @settingsLoadDemo.
  ///
  /// In de, this message translates to:
  /// **'Demo-Daten laden'**
  String get settingsLoadDemo;

  /// No description provided for @settingsSystemTitle.
  ///
  /// In de, this message translates to:
  /// **'System-Status'**
  String get settingsSystemTitle;

  /// No description provided for @settingsConnected.
  ///
  /// In de, this message translates to:
  /// **'Verbunden'**
  String get settingsConnected;

  /// No description provided for @settingsUnreachable.
  ///
  /// In de, this message translates to:
  /// **'Nicht erreichbar'**
  String get settingsUnreachable;

  /// No description provided for @settingsStatusError.
  ///
  /// In de, this message translates to:
  /// **'Fehler'**
  String get settingsStatusError;

  /// No description provided for @settingsBluetooth.
  ///
  /// In de, this message translates to:
  /// **'Web Bluetooth (Waage)'**
  String get settingsBluetooth;

  /// No description provided for @settingsAvailable.
  ///
  /// In de, this message translates to:
  /// **'Verfügbar'**
  String get settingsAvailable;

  /// No description provided for @settingsUnavailable.
  ///
  /// In de, this message translates to:
  /// **'Nicht verfügbar'**
  String get settingsUnavailable;

  /// No description provided for @settingsAppVersion.
  ///
  /// In de, this message translates to:
  /// **'App-Version'**
  String get settingsAppVersion;

  /// No description provided for @settingsCheckAgain.
  ///
  /// In de, this message translates to:
  /// **'Erneut prüfen'**
  String get settingsCheckAgain;

  /// No description provided for @settingsAppearanceLabel.
  ///
  /// In de, this message translates to:
  /// **'Darstellung'**
  String get settingsAppearanceLabel;

  /// No description provided for @settingsAppearanceSystem.
  ///
  /// In de, this message translates to:
  /// **'System'**
  String get settingsAppearanceSystem;

  /// No description provided for @settingsAppearanceLight.
  ///
  /// In de, this message translates to:
  /// **'Hell'**
  String get settingsAppearanceLight;

  /// No description provided for @settingsAppearanceDark.
  ///
  /// In de, this message translates to:
  /// **'Dunkel'**
  String get settingsAppearanceDark;

  /// No description provided for @settingsAppearanceSystemHint.
  ///
  /// In de, this message translates to:
  /// **'Folgt der Einstellung des Geräts (aktuell: {mode}).'**
  String settingsAppearanceSystemHint(String mode);

  /// No description provided for @settingsBackupCreate.
  ///
  /// In de, this message translates to:
  /// **'Backup herunterladen (mit Fotos)'**
  String get settingsBackupCreate;

  /// No description provided for @settingsBackupCreating.
  ///
  /// In de, this message translates to:
  /// **'Backup wird erstellt …'**
  String get settingsBackupCreating;

  /// No description provided for @settingsBackupCreated.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =0{Backup erstellt} =1{Backup mit 1 Foto erstellt} other{Backup mit {count} Fotos erstellt}}'**
  String settingsBackupCreated(int count);

  /// No description provided for @settingsRestore.
  ///
  /// In de, this message translates to:
  /// **'Backup einspielen'**
  String get settingsRestore;

  /// No description provided for @settingsRestoreTitle.
  ///
  /// In de, this message translates to:
  /// **'Backup einspielen?'**
  String get settingsRestoreTitle;

  /// No description provided for @settingsRestoreContent.
  ///
  /// In de, this message translates to:
  /// **'Backup vom {date}: {coffees} Sorten, {brews} Brühungen, {recipes} Rezepte, {photos} Fotos.'**
  String settingsRestoreContent(
    String date,
    String coffees,
    String brews,
    String recipes,
    String photos,
  );

  /// No description provided for @settingsRestoreMerge.
  ///
  /// In de, this message translates to:
  /// **'Zusammenführen'**
  String get settingsRestoreMerge;

  /// No description provided for @settingsRestoreMergeHint.
  ///
  /// In de, this message translates to:
  /// **'Gleiche Einträge werden überschrieben, neuere bleiben erhalten.'**
  String get settingsRestoreMergeHint;

  /// No description provided for @settingsRestoreReplace.
  ///
  /// In de, this message translates to:
  /// **'Alles ersetzen'**
  String get settingsRestoreReplace;

  /// No description provided for @settingsRestoreReplaceHint.
  ///
  /// In de, this message translates to:
  /// **'Löscht alles, was nicht im Backup steht.'**
  String get settingsRestoreReplaceHint;

  /// No description provided for @settingsRestoreConfirm.
  ///
  /// In de, this message translates to:
  /// **'Einspielen'**
  String get settingsRestoreConfirm;

  /// No description provided for @settingsRestoreRunning.
  ///
  /// In de, this message translates to:
  /// **'Backup wird eingespielt …'**
  String get settingsRestoreRunning;

  /// No description provided for @settingsRestoreDone.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{1 Eintrag eingespielt} other{{count} Einträge eingespielt}}'**
  String settingsRestoreDone(int count);

  /// No description provided for @settingsRestoreImagesFailed.
  ///
  /// In de, this message translates to:
  /// **'{count} Einträge eingespielt, {failed} Fotos konnten nicht hochgeladen werden.'**
  String settingsRestoreImagesFailed(String count, String failed);

  /// No description provided for @settingsRestoreFailed.
  ///
  /// In de, this message translates to:
  /// **'Einspielen fehlgeschlagen, es wurde nichts geändert: {error}'**
  String settingsRestoreFailed(String error);

  /// No description provided for @settingsRestoreInvalid.
  ///
  /// In de, this message translates to:
  /// **'Das ist kein BrewList-Backup.'**
  String get settingsRestoreInvalid;

  /// No description provided for @settingsSavedLocally.
  ///
  /// In de, this message translates to:
  /// **'Nur auf diesem Gerät gespeichert, der Server ist nicht erreichbar.'**
  String get settingsSavedLocally;

  /// No description provided for @sharedStarsHalf.
  ///
  /// In de, this message translates to:
  /// **'{value} Sterne'**
  String sharedStarsHalf(String value);

  /// No description provided for @sharedStars.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{1 Stern} other{{count} Sterne}}'**
  String sharedStars(int count);

  /// No description provided for @sharedFreshnessTooltip.
  ///
  /// In de, this message translates to:
  /// **'Röstdatum liegt mehr als {days} Tage zurück'**
  String sharedFreshnessTooltip(String days);

  /// No description provided for @sharedFreshnessBadge.
  ///
  /// In de, this message translates to:
  /// **'> {days} Tage'**
  String sharedFreshnessBadge(String days);

  /// No description provided for @sharedNoConnectionTitle.
  ///
  /// In de, this message translates to:
  /// **'Keine Verbindung zum Server'**
  String get sharedNoConnectionTitle;

  /// No description provided for @sharedNoConnectionMessage.
  ///
  /// In de, this message translates to:
  /// **'PocketBase unter {url} ist nicht erreichbar. Läuft der Backend-Container? Die Server-URL lässt sich in den Einstellungen anpassen.'**
  String sharedNoConnectionMessage(String url);

  /// No description provided for @sharedRequired.
  ///
  /// In de, this message translates to:
  /// **'Pflichtfeld'**
  String get sharedRequired;

  /// No description provided for @sharedInvalidNumber.
  ///
  /// In de, this message translates to:
  /// **'Ungültige Zahl'**
  String get sharedInvalidNumber;

  /// No description provided for @sharedMin.
  ///
  /// In de, this message translates to:
  /// **'Mindestens {value}'**
  String sharedMin(String value);

  /// No description provided for @sharedMax.
  ///
  /// In de, this message translates to:
  /// **'Höchstens {value}'**
  String sharedMax(String value);

  /// No description provided for @sharedDatePickerHelp.
  ///
  /// In de, this message translates to:
  /// **'Datum'**
  String get sharedDatePickerHelp;

  /// No description provided for @sharedClear.
  ///
  /// In de, this message translates to:
  /// **'Leeren'**
  String get sharedClear;

  /// No description provided for @sharedTagHint.
  ///
  /// In de, this message translates to:
  /// **'Note eingeben und Enter drücken'**
  String get sharedTagHint;

  /// No description provided for @sharedNavMore.
  ///
  /// In de, this message translates to:
  /// **'Mehr'**
  String get sharedNavMore;

  /// No description provided for @timerTitle.
  ///
  /// In de, this message translates to:
  /// **'Brüh-Assistent'**
  String get timerTitle;

  /// No description provided for @timerSubtitle.
  ///
  /// In de, this message translates to:
  /// **'Rezept wählen, Timer starten, Phasen folgen.'**
  String get timerSubtitle;

  /// No description provided for @timerSteps.
  ///
  /// In de, this message translates to:
  /// **'Phasen'**
  String get timerSteps;

  /// No description provided for @timerStepGuide.
  ///
  /// In de, this message translates to:
  /// **'Phasen-Leitfaden'**
  String get timerStepGuide;

  /// No description provided for @timerFreeModeHint.
  ///
  /// In de, this message translates to:
  /// **'Freier Modus: Der Timer zählt hoch, ohne Phasen-Vorgaben.'**
  String get timerFreeModeHint;

  /// No description provided for @timerStatusRunning.
  ///
  /// In de, this message translates to:
  /// **'Läuft'**
  String get timerStatusRunning;

  /// No description provided for @timerStatusPaused.
  ///
  /// In de, this message translates to:
  /// **'Pausiert'**
  String get timerStatusPaused;

  /// No description provided for @timerStatusReady.
  ///
  /// In de, this message translates to:
  /// **'Bereit'**
  String get timerStatusReady;

  /// No description provided for @timerStatusDone.
  ///
  /// In de, this message translates to:
  /// **'Fertig'**
  String get timerStatusDone;

  /// No description provided for @timerCoffee.
  ///
  /// In de, this message translates to:
  /// **'Kaffee'**
  String get timerCoffee;

  /// No description provided for @timerSelectCoffee.
  ///
  /// In de, this message translates to:
  /// **'– Kaffee wählen –'**
  String get timerSelectCoffee;

  /// No description provided for @timerCoffeeInStock.
  ///
  /// In de, this message translates to:
  /// **'Vorrat'**
  String get timerCoffeeInStock;

  /// No description provided for @timerRecipe.
  ///
  /// In de, this message translates to:
  /// **'Rezept'**
  String get timerRecipe;

  /// No description provided for @timerFreeMode.
  ///
  /// In de, this message translates to:
  /// **'Freier Modus (ohne Phasen)'**
  String get timerFreeMode;

  /// No description provided for @timerMethod.
  ///
  /// In de, this message translates to:
  /// **'Methode'**
  String get timerMethod;

  /// No description provided for @timerDose.
  ///
  /// In de, this message translates to:
  /// **'Dosis'**
  String get timerDose;

  /// No description provided for @timerRatio.
  ///
  /// In de, this message translates to:
  /// **'Ratio'**
  String get timerRatio;

  /// No description provided for @timerWater.
  ///
  /// In de, this message translates to:
  /// **'Wasser'**
  String get timerWater;

  /// No description provided for @timerTemperature.
  ///
  /// In de, this message translates to:
  /// **'Temperatur'**
  String get timerTemperature;

  /// No description provided for @timerBloom.
  ///
  /// In de, this message translates to:
  /// **'Bloom'**
  String get timerBloom;

  /// No description provided for @timerDecrease.
  ///
  /// In de, this message translates to:
  /// **'{label} verringern'**
  String timerDecrease(String label);

  /// No description provided for @timerIncrease.
  ///
  /// In de, this message translates to:
  /// **'{label} erhöhen'**
  String timerIncrease(String label);

  /// No description provided for @timerPhaseWater.
  ///
  /// In de, this message translates to:
  /// **'+{add} g → Ziel {target} g'**
  String timerPhaseWater(String add, String target);

  /// No description provided for @timerPhaseNoWater.
  ///
  /// In de, this message translates to:
  /// **'Kein Wasser · {seconds} s'**
  String timerPhaseNoWater(String seconds);

  /// No description provided for @timerSemantics.
  ///
  /// In de, this message translates to:
  /// **'Timer {elapsed}'**
  String timerSemantics(String elapsed);

  /// No description provided for @timerSemanticsOfTotal.
  ///
  /// In de, this message translates to:
  /// **'Timer {elapsed} von {total}'**
  String timerSemanticsOfTotal(String elapsed, String total);

  /// No description provided for @timerWeight.
  ///
  /// In de, this message translates to:
  /// **'Gewicht'**
  String get timerWeight;

  /// No description provided for @timerFlowRate.
  ///
  /// In de, this message translates to:
  /// **'Flow-Rate'**
  String get timerFlowRate;

  /// No description provided for @timerScale.
  ///
  /// In de, this message translates to:
  /// **'Waage'**
  String get timerScale;

  /// No description provided for @timerTare.
  ///
  /// In de, this message translates to:
  /// **'Tara'**
  String get timerTare;

  /// No description provided for @timerDisconnect.
  ///
  /// In de, this message translates to:
  /// **'Trennen'**
  String get timerDisconnect;

  /// No description provided for @timerTargetWater.
  ///
  /// In de, this message translates to:
  /// **'Soll-Wassermenge'**
  String get timerTargetWater;

  /// No description provided for @timerPhaseTarget.
  ///
  /// In de, this message translates to:
  /// **'Phasenziel'**
  String get timerPhaseTarget;

  /// No description provided for @timerConnecting.
  ///
  /// In de, this message translates to:
  /// **'Verbinde…'**
  String get timerConnecting;

  /// No description provided for @timerConnectScale.
  ///
  /// In de, this message translates to:
  /// **'Bluetooth-Waage verbinden'**
  String get timerConnectScale;

  /// No description provided for @timerManualMode.
  ///
  /// In de, this message translates to:
  /// **'Manueller Modus – dieser Browser unterstützt kein Web Bluetooth (z. B. Safari/iPadOS).'**
  String get timerManualMode;

  /// No description provided for @timerPause.
  ///
  /// In de, this message translates to:
  /// **'Pause'**
  String get timerPause;

  /// No description provided for @timerResume.
  ///
  /// In de, this message translates to:
  /// **'Weiter'**
  String get timerResume;

  /// No description provided for @timerStart.
  ///
  /// In de, this message translates to:
  /// **'Start'**
  String get timerStart;

  /// No description provided for @timerReset.
  ///
  /// In de, this message translates to:
  /// **'Zurücksetzen'**
  String get timerReset;

  /// No description provided for @timerFinish.
  ///
  /// In de, this message translates to:
  /// **'Abschließen & Loggen'**
  String get timerFinish;

  /// No description provided for @timerNext.
  ///
  /// In de, this message translates to:
  /// **'noch {seconds} s → {title}'**
  String timerNext(String seconds, String title);

  /// No description provided for @timerSoundOn.
  ///
  /// In de, this message translates to:
  /// **'Signaltöne einschalten'**
  String get timerSoundOn;

  /// No description provided for @timerSoundOff.
  ///
  /// In de, this message translates to:
  /// **'Signaltöne ausschalten'**
  String get timerSoundOff;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
