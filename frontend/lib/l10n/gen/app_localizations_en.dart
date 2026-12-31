// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get brewsLogBrew => 'Log brew';

  @override
  String get brewsLogTitle => 'My brew log';

  @override
  String get brewsEmptyTitle => 'No brews yet';

  @override
  String get brewsEmptyMessage =>
      'Start the brew assistant or log a brew directly.';

  @override
  String get brewsToAssistant => 'Open brew assistant';

  @override
  String get brewsNoMatchesTitle => 'No matches';

  @override
  String get brewsNoMatchesMessage => 'Adjust the filters.';

  @override
  String get brewsFilterAllCoffees => 'All coffees';

  @override
  String get brewsFilterCoffee => 'Coffee';

  @override
  String get brewsFilterAllMethods => 'All methods';

  @override
  String get brewsFilterAnyRating => 'Any rating';

  @override
  String brewsFilterMinRating(String rating) {
    return '$rating+ ★';
  }

  @override
  String get brewsDeletedCoffee => 'Deleted coffee';

  @override
  String get brewsDetailTitle => 'Brew';

  @override
  String get brewsNotFound => 'Brew not found';

  @override
  String get brewsDeleteTitle => 'Delete brew?';

  @override
  String brewsDeleteMessage(String dose) {
    return 'The dose of $dose will be added back to your stock.';
  }

  @override
  String get brewsDeleted => 'Brew deleted';

  @override
  String get brewsMoreActions => 'More actions';

  @override
  String get brewsGoToCoffee => 'Go to coffee';

  @override
  String get brewsFlavorWheel => 'Flavor wheel';

  @override
  String brewsFlavorWheelSemantics(String values) {
    return 'Flavor wheel: $values';
  }

  @override
  String get brewsLegendThisBrew => 'This brew';

  @override
  String get brewsLegendCoffeeAverage => 'Avg. for this coffee';

  @override
  String get brewsNoSensory =>
      'No sensory values recorded. Add them via “Edit”.';

  @override
  String get brewsParameters => 'Parameters';

  @override
  String get brewsDose => 'Dose';

  @override
  String get brewsWater => 'Water';

  @override
  String get brewsRatio => 'Ratio';

  @override
  String get brewsTemperature => 'Temperature';

  @override
  String get brewsBrewTimeTile => 'Brew time';

  @override
  String get brewsGrindSize => 'Grind size';

  @override
  String get brewsNotes => 'Notes';

  @override
  String get brewsNoNotes => 'No notes.';

  @override
  String get brewsRepeatRecipe => 'Repeat this recipe';

  @override
  String get brewsLogWithParams => 'Log directly with these parameters';

  @override
  String get brewsAcidity => 'Acidity';

  @override
  String get brewsSweetness => 'Sweetness';

  @override
  String get brewsBody => 'Body';

  @override
  String get brewsBitterness => 'Bitterness';

  @override
  String get brewsAroma => 'Aroma';

  @override
  String get brewsEditTitle => 'Edit brew';

  @override
  String get brewsNoBrewForCoffee => 'There are no brews for this coffee yet.';

  @override
  String brewsParamsApplied(String date) {
    return 'Parameters from $date applied';
  }

  @override
  String brewsDepleted(String name) {
    return '“$name” is used up (stock ≤ 0 g).';
  }

  @override
  String get brewsMoveToArchive => 'Archive';

  @override
  String brewsSavedDeducted(String dose) {
    return 'Brew saved – $dose deducted from stock';
  }

  @override
  String get brewsChangesSaved => 'Changes saved';

  @override
  String get brewsSectionCoffeeRecipe => 'Coffee & recipe';

  @override
  String get brewsCoffeeRequired => 'Coffee *';

  @override
  String get brewsSelectCoffee => 'Please select a coffee';

  @override
  String get brewsTakeLast => 'Use last parameters for this coffee';

  @override
  String get brewsRecipeOptional => 'Recipe (optional)';

  @override
  String get brewsDateTime => 'Date & time';

  @override
  String get brewsMethod => 'Method';

  @override
  String get brewsYield => 'Yield';

  @override
  String brewsRatioValue(String ratio) {
    return 'Ratio: $ratio';
  }

  @override
  String brewsOverdraw(String available) {
    return 'Only $available left in stock – at most $available will be deducted.';
  }

  @override
  String get brewsWaterTemp => 'Water temperature';

  @override
  String get brewsBrewTime => 'Brew time';

  @override
  String get brewsBrewTimeHint => 'm:ss, e.g. 2:45';

  @override
  String get brewsBrewTimeFormat => 'Format m:ss';

  @override
  String get brewsGrinder => 'Grinder';

  @override
  String get brewsGrindHint => 'e.g. 22 clicks';

  @override
  String get brewsSectionRating => 'Rating & sensory';

  @override
  String get brewsNotesHint => 'Taste impressions, adjustments for next time…';

  @override
  String get brewsSaveBrew => 'Save brew';

  @override
  String get brewsNotRated => 'not rated';

  @override
  String get brewsBag => 'Bag';

  @override
  String get brewsBagAuto => 'Automatic (open, oldest first)';

  @override
  String brewsBagRoasted(String date) {
    return 'roasted $date';
  }

  @override
  String get brewsSearchHint => 'Search notes, coffee, recipe or grinder…';

  @override
  String get brewsClearSearch => 'Clear search';

  @override
  String get brewsPeriodAll => 'Any time';

  @override
  String brewsPeriodDays(String days) {
    return 'Last $days days';
  }

  @override
  String get brewsPeriodYear => 'This year';

  @override
  String get brewsPeriodCustom => 'Choose dates …';

  @override
  String get brewsSectionMeasurements => 'Measurements (optional)';

  @override
  String get brewsBeverage => 'Beverage weight';

  @override
  String get brewsBeverageEstimated => 'beverage weight estimated';

  @override
  String get brewsExtraction => 'Extraction';

  @override
  String brewsExtractionValue(String value) {
    return 'Extraction: $value %';
  }

  @override
  String get brewsWaterRecipe => 'Water / water recipe';

  @override
  String get brewsWaterRecipeHint => 'e.g. Volvic, Third Wave Water';

  @override
  String get brewsWaterHardness => 'Water hardness';

  @override
  String get brewsPressure => 'Pressure';

  @override
  String get brewsPreinfusion => 'Preinfusion';

  @override
  String coffeesOpened(String name) {
    return 'Opened “$name”';
  }

  @override
  String coffeesArchived(String name) {
    return 'Moved “$name” to the archive';
  }

  @override
  String coffeesReactivated(String name) {
    return '“$name” is active again';
  }

  @override
  String coffeesAddedToShopping(String name) {
    return 'Added “$name” to the shopping list';
  }

  @override
  String get coffeesShow => 'Show';

  @override
  String coffeesDeleteTitle(String name) {
    return 'Delete “$name”?';
  }

  @override
  String get coffeesDeleteMessageNone =>
      'This coffee will be permanently deleted.';

  @override
  String coffeesDeleteMessageBrews(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'All $count associated brews will also be deleted and will then be missing from the brew log, statistics and export. Tip: better move used-up bags to the archive (“Empty”) – that way everything is kept.',
      one: 'The associated brew will also be deleted and will then be missing from the brew log, statistics and export. Tip: better move used-up bags to the archive (“Empty”) – that way everything is kept.',
    );
    return '$_temp0';
  }

  @override
  String coffeesDeleted(String name) {
    return 'Deleted “$name”';
  }

  @override
  String get coffeesFavoriteRemove => 'Remove favorite';

  @override
  String get coffeesFavoriteAdd => 'Mark as favorite';

  @override
  String coffeesNotes(String notes) {
    return 'Notes: $notes';
  }

  @override
  String get coffeesUsedUp => 'Used up';

  @override
  String coffeesGramsLeft(String grams) {
    return '$grams g left';
  }

  @override
  String coffeesShelfRemaining(String remaining, String bag) {
    return '~$remaining g / $bag g left';
  }

  @override
  String get coffeesSealed => 'sealed';

  @override
  String get coffeesOpen => 'Open';

  @override
  String coffeesBoughtOn(String date) {
    return 'Bought on $date';
  }

  @override
  String get coffeesReorder => 'Reorder';

  @override
  String get coffeesCoffee => 'Coffee';

  @override
  String get coffeesNotFound => 'Coffee not found';

  @override
  String get coffeesFavorite => 'Favorite';

  @override
  String get coffeesRemaining => 'Remaining';

  @override
  String coffeesBrewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count brews',
      one: '1 brew',
    );
    return '$_temp0';
  }

  @override
  String get coffeesOpenBag => 'Open bag';

  @override
  String get coffeesStartAssistant => 'Start brew assistant';

  @override
  String get coffeesLog => 'Log';

  @override
  String get coffeesBuyAgain => 'Reorder';

  @override
  String coffeesStartMethodBrew(String method) {
    return 'Start $method brew';
  }

  @override
  String get coffeesOrigin => 'Origin';

  @override
  String get coffeesRegion => 'Region';

  @override
  String get coffeesProcess => 'Process';

  @override
  String get coffeesAltitude => 'Altitude';

  @override
  String get coffeesRoastLevel => 'Roast level';

  @override
  String get coffeesPrice => 'Price';

  @override
  String get coffeesRoastDate => 'Roast date';

  @override
  String get coffeesLevelHigh => 'High';

  @override
  String get coffeesLevelMedium => 'Medium';

  @override
  String get coffeesLevelLow => 'Low';

  @override
  String get coffeesSensoryEmpty =>
      'Sensory averages appear after the first rated brew.';

  @override
  String get coffeesAcidity => 'Acidity';

  @override
  String get coffeesSweetness => 'Sweetness';

  @override
  String get coffeesBody => 'Body';

  @override
  String get coffeesBitterness => 'Bitterness';

  @override
  String get coffeesAroma => 'Aroma';

  @override
  String get coffeesMoreActions => 'More actions';

  @override
  String get coffeesShowBrews => 'Show brews';

  @override
  String get coffeesMarkEmpty => 'Mark as used up';

  @override
  String get coffeesReactivate => 'Reactivate';

  @override
  String get coffeesFilterAll => 'All';

  @override
  String get coffeesFilterActive => 'Open';

  @override
  String get coffeesFilterStock => 'In stock';

  @override
  String get coffeesFilterEmpty => 'Empty';

  @override
  String get coffeesFilterFavorites => 'Favorites';

  @override
  String get coffeesFilterLight => 'Light';

  @override
  String get coffeesFilterMedium => 'Medium';

  @override
  String get coffeesFilterDark => 'Dark';

  @override
  String get coffeesAdd => 'Add coffee';

  @override
  String get coffeesMyStock => 'My stock';

  @override
  String get coffeesListTitle => 'Coffee list';

  @override
  String get coffeesCatalog => 'Catalog';

  @override
  String get coffeesShelf => 'Shelf';

  @override
  String coffeesRoasterFilter(String name) {
    return 'Roaster: $name';
  }

  @override
  String get coffeesEmptyTitle => 'No coffees yet';

  @override
  String get coffeesEmptyMessage =>
      'Add your first bag – import it from the list or enter it manually.';

  @override
  String get coffeesNoResults => 'No results';

  @override
  String get coffeesNoResultsMessage => 'Adjust your search or filters.';

  @override
  String get coffeesSearchHint => 'Search coffee, origin or roaster…';

  @override
  String get coffeesClearSearch => 'Clear search';

  @override
  String get coffeesShelfActive => 'Opened / Open';

  @override
  String get coffeesShelfActiveShort => 'Open';

  @override
  String get coffeesShelfStock => 'Unopened / In stock';

  @override
  String get coffeesShelfStockShort => 'In stock';

  @override
  String get coffeesShelfEmpty => 'Used up / Archive';

  @override
  String get coffeesShelfEmptyShort => 'Archive';

  @override
  String get coffeesNoBags => 'No bags';

  @override
  String get coffeesEditTitle => 'Edit coffee';

  @override
  String get coffeesTabImport => 'Import from list';

  @override
  String get coffeesTabManual => 'Complete / Manual';

  @override
  String coffeesImageLoadFailed(String error) {
    return 'Couldn\'t load image: $error';
  }

  @override
  String get coffeesPickFirst =>
      'Please pick a coffee from the list first or enter it manually.';

  @override
  String get coffeesChangesSaved => 'Changes saved';

  @override
  String coffeesAdded(String name) {
    return 'Added “$name”';
  }

  @override
  String get coffeesSectionBasics => 'Basics';

  @override
  String get coffeesNameLabel => 'Name *';

  @override
  String get coffeesNameRequired => 'Please enter a name';

  @override
  String get coffeesRoaster => 'Roaster';

  @override
  String get coffeesRoasterLinked => 'Linked to a saved roaster';

  @override
  String get coffeesRoasterHelper => 'Type for suggestions from “Roasters”';

  @override
  String get coffeesCountry => 'Country of origin';

  @override
  String get coffeesAltitudeHint => 'e.g. 1950m';

  @override
  String get coffeesTastingNotes => 'Tasting notes';

  @override
  String get coffeesSectionPurchase => 'Purchase & stock';

  @override
  String get coffeesPurchaseDate => 'Purchase date';

  @override
  String get coffeesBagSize => 'Bag size';

  @override
  String get coffeesRemainingCorrection => 'Remaining (correction)';

  @override
  String get coffeesStatus => 'Status';

  @override
  String get coffeesSectionPhoto => 'Photo';

  @override
  String get coffeesReplacePhoto => 'Replace photo';

  @override
  String get coffeesChoosePhoto => 'Choose photo';

  @override
  String get coffeesRemove => 'Remove';

  @override
  String get coffeesPhotoHint => 'Resized to a maximum width of 1200 px.';

  @override
  String get coffeesImportSearchHint =>
      'Search coffee, country, region or flavor…';

  @override
  String coffeesImportLocal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Local data ($count results). An external API can be configured in Settings.',
      one: 'Local data (1 result). An external API can be configured in Settings.',
    );
    return '$_temp0';
  }

  @override
  String get coffeesImportFallback =>
      'External API unreachable – using the local list.';

  @override
  String get coffeesImportExternal => 'Results from external coffee API';

  @override
  String coffeesImportEmptyMessage(String tab) {
    return 'Any coffee can be entered freely in the “$tab” tab.';
  }

  @override
  String get coffeesBags => 'Bags';

  @override
  String get coffeesBagAdd => 'Add bag';

  @override
  String get coffeesBagEdit => 'Edit bag';

  @override
  String coffeesBagAdded(String name) {
    return 'Bag added to “$name”';
  }

  @override
  String get coffeesBagDeleteTitle => 'Delete bag?';

  @override
  String get coffeesBagDeleteMessage =>
      'Brews from this bag stay in the log. Tip: mark used-up bags as empty instead, so the purchase price keeps counting in the statistics.';

  @override
  String get coffeesBagDeleted => 'Bag deleted';

  @override
  String get coffeesBagsNone => 'No bags in stock.';

  @override
  String coffeesBagsShowEmpty(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Show $count empty bags',
      one: 'Show 1 empty bag',
    );
    return '$_temp0';
  }

  @override
  String get coffeesBagsHideEmpty => 'Hide empty bags';

  @override
  String get coffeesFreeze => 'Freeze';

  @override
  String get coffeesThaw => 'Thaw';

  @override
  String coffeesFrozen(String name) {
    return '“$name” frozen, its age is on hold';
  }

  @override
  String coffeesThawed(String name) {
    return '“$name” thawed';
  }

  @override
  String get coffeesPeakTitle => 'Peak window';

  @override
  String coffeesPeakWindow(String from, String to) {
    return 'Day $from–$to';
  }

  @override
  String get coffeesPeakFrom => 'From';

  @override
  String get coffeesPeakTo => 'To';

  @override
  String get coffeesDaysUnit => 'days after roasting';

  @override
  String get coffeesPeakHelper =>
      'Leave empty for the default of the roast level.';

  @override
  String get coffeesPeakInvalid => '1 to 730 days';

  @override
  String get coffeesPeakOrder => 'Must be after the start';

  @override
  String get coffeesAdjustTitle => 'Adjust stock';

  @override
  String coffeesAdjustCurrent(String name, String amount) {
    return '$name: $amount left';
  }

  @override
  String get coffeesAdjustAmount => 'Amount removed';

  @override
  String get coffeesAdjustNewRemaining => 'Actual amount left';

  @override
  String get coffeesAdjustNote => 'Note (optional)';

  @override
  String coffeesAdjustDone(String amount) {
    return 'Stock adjusted, $amount left';
  }

  @override
  String get coffeesAdjustUndo => 'Undo';

  @override
  String get coffeesAdjustUndone => 'Adjustment undone';

  @override
  String get coffeesAdjustments => 'Stock adjustments';

  @override
  String coffeesAdjustShowAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Show all $count',
    );
    return '$_temp0';
  }

  @override
  String get coffeesReasonDialIn => 'Dialing in';

  @override
  String get coffeesReasonSpilled => 'Spilled';

  @override
  String get coffeesReasonGifted => 'Given away';

  @override
  String get coffeesReasonCorrection => 'Correction';

  @override
  String get coffeesReasonOther => 'Other';

  @override
  String coffeesSortBy(String sort) {
    return 'Sort: $sort';
  }

  @override
  String get coffeesSortStandard => 'Status and favorites';

  @override
  String get coffeesSortName => 'Name';

  @override
  String get coffeesSortRoastNewest => 'Freshest roast first';

  @override
  String get coffeesSortRoastOldest => 'Oldest roast first';

  @override
  String get coffeesSortRating => 'Best rating first';

  @override
  String get coffeesSortRemaining => 'Most left first';

  @override
  String get coffeesSortLastBrewed => 'Recently brewed';

  @override
  String get appTitle => 'BrewList';

  @override
  String get commonSave => 'Save';

  @override
  String get commonSaving => 'Saving…';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonClose => 'Close';

  @override
  String get commonAdd => 'Add';

  @override
  String get commonSearch => 'Search';

  @override
  String get commonRetry => 'Try again';

  @override
  String get commonYes => 'yes';

  @override
  String get commonNo => 'no';

  @override
  String get commonNone => '–';

  @override
  String commonError(String error) {
    return 'Error: $error';
  }

  @override
  String commonSaveFailed(String error) {
    return 'Saving failed: $error';
  }

  @override
  String get coreNavCoffees => 'Coffee list';

  @override
  String get coreNavCoffeesShort => 'Coffee';

  @override
  String get coreNavTimer => 'Brew timer';

  @override
  String get coreNavTimerShort => 'Timer';

  @override
  String get coreNavLog => 'Brew log';

  @override
  String get coreNavLogShort => 'Log';

  @override
  String get coreNavRecipes => 'Recipes';

  @override
  String get coreNavRoasters => 'Roasters';

  @override
  String get coreNavInsights => 'Insights';

  @override
  String get coreNavSettings => 'Settings';

  @override
  String get coreFreshnessUnknown => 'Roast date unknown';

  @override
  String coreFreshnessFuture(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Roast in $count days',
      one: 'Roast in 1 day',
    );
    return '$_temp0';
  }

  @override
  String get coreFreshnessToday => 'Roasted today';

  @override
  String coreFreshnessDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Roasted $count days ago',
      one: 'Roasted 1 day ago',
    );
    return '$_temp0';
  }

  @override
  String coreStageOver(String days) {
    return 'Over $days days';
  }

  @override
  String get coreStageFrozen => 'Frozen';

  @override
  String coreStageResting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ready in $count days',
      one: 'Ready in 1 day',
    );
    return '$_temp0';
  }

  @override
  String coreStagePeak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'At its peak, $count days left',
      one: 'At its peak, 1 day left',
      zero: 'Peak window ends today',
    );
    return '$_temp0';
  }

  @override
  String get coreStageFading => 'Past its peak';

  @override
  String get dataMethodVollautomat => 'Bean-to-cup';

  @override
  String get dataMethodOther => 'Other';

  @override
  String get dataProcessWashed => 'Washed';

  @override
  String get dataProcessNatural => 'Natural';

  @override
  String get dataProcessHoney => 'Honey';

  @override
  String get dataProcessAnaerobic => 'Anaerobic';

  @override
  String get dataProcessOther => 'Other';

  @override
  String get dataRoastLight => 'Light';

  @override
  String get dataRoastMedium => 'Medium';

  @override
  String get dataRoastDark => 'Dark';

  @override
  String get dataRoastOmni => 'Omni';

  @override
  String get dataRoastLightLong => 'Light roast';

  @override
  String get dataRoastMediumLong => 'Medium roast';

  @override
  String get dataRoastDarkLong => 'Dark roast';

  @override
  String get dataRoastOmniLong => 'Omni roast';

  @override
  String get dataStatusActive => 'Open';

  @override
  String get dataStatusStock => 'In stock';

  @override
  String get dataStatusEmpty => 'Empty';

  @override
  String get dataCsvDate => 'Date';

  @override
  String get dataCsvCoffee => 'Coffee';

  @override
  String get dataCsvRoaster => 'Roaster';

  @override
  String get dataCsvMethod => 'Method';

  @override
  String get dataCsvRecipe => 'Recipe';

  @override
  String get dataCsvDose => 'Dose (g)';

  @override
  String get dataCsvWater => 'Water (g)';

  @override
  String get dataCsvRatio => 'Ratio';

  @override
  String get dataCsvTemp => 'Temperature (°C)';

  @override
  String get dataCsvGrinder => 'Grinder';

  @override
  String get dataCsvGrindSetting => 'Grind size';

  @override
  String get dataCsvBrewTime => 'Brew time (s)';

  @override
  String get dataCsvRating => 'Rating';

  @override
  String get dataCsvAcidity => 'Acidity';

  @override
  String get dataCsvSweetness => 'Sweetness';

  @override
  String get dataCsvBody => 'Body';

  @override
  String get dataCsvBitterness => 'Bitterness';

  @override
  String get dataCsvAroma => 'Aroma';

  @override
  String get dataCsvNotes => 'Notes';

  @override
  String get dataCsvName => 'Name';

  @override
  String get dataCsvCountry => 'Country';

  @override
  String get dataCsvRegion => 'Region';

  @override
  String get dataCsvAltitude => 'Altitude';

  @override
  String get dataCsvProcess => 'Process';

  @override
  String get dataCsvRoastLevel => 'Roast level';

  @override
  String get dataCsvTastingNotes => 'Tasting notes';

  @override
  String get dataCsvPurchaseDate => 'Purchase date';

  @override
  String get dataCsvRoastDate => 'Roast date';

  @override
  String get dataCsvBagSize => 'Bag (g)';

  @override
  String get dataCsvRemaining => 'Remaining (g)';

  @override
  String get dataCsvPrice => 'Price (€)';

  @override
  String get dataCsvStatus => 'Status';

  @override
  String get dataCsvFavorite => 'Favorite';

  @override
  String get dataScaleNoneSelected => 'No scale selected.';

  @override
  String get dataScaleNeedsHttps =>
      'Web Bluetooth requires HTTPS or localhost.';

  @override
  String dataScaleConnectFailed(String error) {
    return 'Connection failed: $error';
  }

  @override
  String get dataScaleUnsupported => 'Web Bluetooth not available';

  @override
  String get dataScaleNoProtocol =>
      'Scale connected, but no supported protocol found.';

  @override
  String dataLocationUnavailable(String error) {
    return 'Location not available: $error';
  }

  @override
  String get dataLocationNoAccess => 'No location access';

  @override
  String get dataLocationNotSupported => 'Geolocation not available';

  @override
  String get dataLocationDenied => 'denied';

  @override
  String get dataCsvExtraction => 'Extraction (%)';

  @override
  String get dataCsvBeverage => 'Beverage (g)';

  @override
  String get dataCsvWaterRecipe => 'Water';

  @override
  String get dataCsvHardness => 'Water hardness (°dH)';

  @override
  String get dataCsvPressure => 'Pressure (bar)';

  @override
  String get dataCsvPreinfusion => 'Preinfusion (s)';

  @override
  String get equipmentTitle => 'Equipment & maintenance';

  @override
  String get equipmentManage => 'Manage equipment & maintenance';

  @override
  String get equipmentAdd => 'Add equipment';

  @override
  String get equipmentEmpty => 'No equipment yet';

  @override
  String get equipmentEmptyMessage =>
      'Add your grinder, brewer or kettle to select them for brews and get maintenance reminders.';

  @override
  String get equipmentType => 'Type';

  @override
  String get equipmentName => 'Name';

  @override
  String get equipmentNameRequired => 'Please enter a name';

  @override
  String get equipmentNotes => 'Notes';

  @override
  String get equipmentTypeGrinder => 'Grinder';

  @override
  String get equipmentTypeBrewer => 'Brewer';

  @override
  String get equipmentTypeMachine => 'Espresso machine';

  @override
  String get equipmentTypeKettle => 'Kettle';

  @override
  String get equipmentTypeScale => 'Scale';

  @override
  String get equipmentTypeFilter => 'Filter';

  @override
  String get equipmentTypeOther => 'Other';

  @override
  String get equipmentTaskClean => 'Clean';

  @override
  String get equipmentTaskBackflush => 'Backflush';

  @override
  String get equipmentTaskDescale => 'Descale';

  @override
  String get equipmentSuggestTasks => 'Create maintenance reminders';

  @override
  String equipmentEveryDays(String task, String days) {
    return '$task every $days days';
  }

  @override
  String equipmentUses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count brews',
      one: '1 brew',
      zero: 'not used yet',
    );
    return '$_temp0';
  }

  @override
  String equipmentDeleteTitle(String name) {
    return 'Delete “$name”?';
  }

  @override
  String get equipmentDeleteMessage =>
      'Its maintenance reminders are deleted too. Brews are kept.';

  @override
  String get equipmentDeleted => 'Equipment deleted';

  @override
  String get equipmentTaskAdd => 'Add reminder';

  @override
  String get equipmentTaskTitle => 'Task';

  @override
  String get equipmentTaskMenu => 'More actions';

  @override
  String get equipmentIntervalDays => 'Every … days';

  @override
  String get equipmentIntervalBrews => 'Every … brews';

  @override
  String get equipmentIntervalHelper =>
      'One is enough. With both set, whichever comes first counts.';

  @override
  String get equipmentIntervalInvalid => 'Please enter a whole number';

  @override
  String get equipmentIntervalRequired => 'Enter days or brews';

  @override
  String get equipmentMarkDone => 'Done';

  @override
  String equipmentTaskDone(String task) {
    return '“$task” done, the interval starts over';
  }

  @override
  String equipmentLastDone(String date) {
    return 'last done $date';
  }

  @override
  String get equipmentDue => 'Due now';

  @override
  String equipmentDueInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'in $count days',
      one: 'in 1 day',
    );
    return '$_temp0';
  }

  @override
  String equipmentDueInBrews(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'after $count brews',
      one: 'after 1 brew',
    );
    return '$_temp0';
  }

  @override
  String equipmentHint(String items) {
    return 'Maintenance due: $items';
  }

  @override
  String get equipmentUsed => 'Equipment used';

  @override
  String get insightsPeriodWeek => '7 days';

  @override
  String get insightsPeriodMonth => '30 days';

  @override
  String get insightsPeriodYear => '1 year';

  @override
  String get insightsPeriodAll => 'All time';

  @override
  String get insightsUnknown => 'Unknown';

  @override
  String get insightsMonthsShort =>
      'Jan,Feb,Mar,Apr,May,Jun,Jul,Aug,Sep,Oct,Nov,Dec';

  @override
  String insightsDayLabel(String day, String month) {
    return '$month/$day';
  }

  @override
  String get insightsTitle => 'Insights';

  @override
  String get insightsEmptyTitle => 'No data yet';

  @override
  String get insightsEmptyMessage =>
      'Statistics appear once brews have been logged.';

  @override
  String get insightsKpiBrews => 'Brews';

  @override
  String insightsKpiBrewsSub(String avg) {
    return 'avg $avg / day';
  }

  @override
  String get insightsKpiConsumption => 'Consumption';

  @override
  String insightsKpiConsumptionSub(String grams) {
    return '$grams g / cup';
  }

  @override
  String get insightsKpiCost => 'Coffee cost';

  @override
  String insightsKpiCostSub(String avg, String spend) {
    return 'avg $avg / cup · purchases $spend';
  }

  @override
  String get insightsKpiTopMethod => 'Top method';

  @override
  String insightsKpiTopMethodSub(String percent, String rating) {
    return '$percent % · avg $rating ★';
  }

  @override
  String insightsKpiTopMethodSubNone(String rating) {
    return 'avg $rating ★';
  }

  @override
  String get insightsChartHistory => 'Trend';

  @override
  String get insightsMetricCups => 'Cups';

  @override
  String get insightsMetricGrams => 'Grams';

  @override
  String get insightsMetricRating => 'Avg ★';

  @override
  String insightsTooltipCups(String value) {
    return '$value cups';
  }

  @override
  String get insightsChartOrigins => 'Origin countries';

  @override
  String get insightsChartMethods => 'Brew methods';

  @override
  String get insightsChartAromas => 'Tasting notes cloud';

  @override
  String get insightsChartTopCoffees => 'Top coffees';

  @override
  String get insightsChartSweetSpot => 'Sweet spot';

  @override
  String get insightsSweetSpotEmpty =>
      'Rate your brews to see the best parameters per coffee.';

  @override
  String get insightsSweetSpotCoffee => 'Coffee';

  @override
  String insightsSweetSpotBasedOn(int count, String rating) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Based on the $count top-rated brews (avg $rating ★)',
      one: 'Based on the top-rated brew (avg $rating ★)',
    );
    return '$_temp0';
  }

  @override
  String get insightsSweetSpotTemp => 'Temperature';

  @override
  String get insightsSweetSpotRatio => 'Ratio';

  @override
  String get insightsSweetSpotGrind => 'Grind size';

  @override
  String get insightsSweetSpotMethod => 'Method';

  @override
  String insightsSweetSpotGrinder(String grinder) {
    return 'Grinder: $grinder';
  }

  @override
  String get insightsNoData => 'No data';

  @override
  String get insightsOther => 'Other';

  @override
  String get insightsAromasEmpty =>
      'No tasting notes recorded for the brewed coffees yet.';

  @override
  String insightsBrewedTimes(int count) {
    return 'Brewed $count×';
  }

  @override
  String get insightsRankingEmpty => 'No rated brews in this period yet.';

  @override
  String insightsRatedBrews(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rated brews',
      one: '1 rated brew',
    );
    return '$_temp0';
  }

  @override
  String get loginPassword => 'Password';

  @override
  String get loginSubmit => 'Log in';

  @override
  String get loginLogout => 'Log out';

  @override
  String get loginWrongPassword => 'Wrong password.';

  @override
  String get loginTooManyAttempts => 'Too many attempts. Please wait a minute.';

  @override
  String get loginFailed => 'The server cannot be reached.';

  @override
  String get loginShowPassword => 'Show password';

  @override
  String get loginHidePassword => 'Hide password';

  @override
  String get recipesTitle => 'Calculator & recipes';

  @override
  String get recipesNewCustom => 'Custom recipe';

  @override
  String get recipesNewShort => 'New';

  @override
  String get recipesLibrary => 'Recipe library';

  @override
  String get recipesCalculator => 'Brew calculator';

  @override
  String get recipesFilter => 'Filter';

  @override
  String get recipesEspresso => 'Espresso';

  @override
  String get recipesCoffeeAmount => 'Coffee amount';

  @override
  String get recipesBrewRatio => 'Brew ratio';

  @override
  String get recipesYield => 'Yield';

  @override
  String get recipesWater => 'Water';

  @override
  String get recipesCoffee => 'Coffee';

  @override
  String get recipesBloomWater => 'Bloom water';

  @override
  String get recipesBloomHint => '3 × dose';

  @override
  String get recipesScaleRecipe => 'Scale recipe';

  @override
  String get recipesFreeMode => 'Free mode';

  @override
  String get recipesBrewWithValues => 'Brew with these values';

  @override
  String get recipesBrew => 'Brew';

  @override
  String get recipesEmptyTitle => 'No recipes';

  @override
  String get recipesEmptyMessage =>
      'Preset recipes can be restored in Settings.';

  @override
  String recipesDeleteConfirm(String name) {
    return 'Delete “$name”?';
  }

  @override
  String get recipesDeleted => 'Recipe deleted';

  @override
  String get recipesAuthorOwn => 'Custom';

  @override
  String get recipesPreset => 'Preset';

  @override
  String get recipesActions => 'Actions';

  @override
  String get recipesDuplicate => 'Duplicate & adjust';

  @override
  String recipesPhaseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count steps',
      one: '1 step',
    );
    return '$_temp0';
  }

  @override
  String recipesCopyName(String name) {
    return '$name (copy)';
  }

  @override
  String recipesDefaultPhaseTitle(String step) {
    return 'Step $step';
  }

  @override
  String get recipesDefaultBloomTitle => 'Bloom';

  @override
  String get recipesDefaultBloomHint => 'Wet the grounds evenly';

  @override
  String get recipesDefaultPourTitle => 'Pour';

  @override
  String get recipesDefaultPourHint => 'Pour in circles';

  @override
  String get recipesDefaultDrawdownTitle => 'Drawdown';

  @override
  String get recipesDefaultDrawdownHint => 'Let it drain';

  @override
  String recipesSaved(String name) {
    return 'Recipe “$name” saved';
  }

  @override
  String get recipesEditTitle => 'Edit recipe';

  @override
  String get recipesNewTitle => 'New recipe';

  @override
  String get recipesSectionGeneral => 'General';

  @override
  String get recipesNameLabel => 'Name *';

  @override
  String get recipesNameRequired => 'Please enter a name';

  @override
  String get recipesAuthor => 'Author';

  @override
  String get recipesMethod => 'Method';

  @override
  String get recipesDose => 'Dose';

  @override
  String get recipesRatioLabel => 'Ratio 1:';

  @override
  String get recipesTemp => 'Temp.';

  @override
  String get recipesDescription => 'Description';

  @override
  String get recipesPhases => 'Steps';

  @override
  String recipesScaleWater(String target) {
    return 'Scale water amounts to $target g';
  }

  @override
  String get recipesPhaseTitle => 'Title';

  @override
  String get recipesMoveUp => 'Move up';

  @override
  String get recipesMoveDown => 'Move down';

  @override
  String get recipesRemovePhase => 'Remove step';

  @override
  String get recipesWaterAdd => '+ Water';

  @override
  String get recipesDuration => 'Duration';

  @override
  String get recipesPourHint => 'Pour note';

  @override
  String get recipesAddPhase => 'Add step';

  @override
  String get shareAction => 'Share';

  @override
  String shareTitle(String name) {
    return 'Share “$name”';
  }

  @override
  String get shareQr => 'QR code containing the recipe';

  @override
  String get shareQrTooLong =>
      'The recipe is too long for a QR code. The link still works.';

  @override
  String get shareCopyLink => 'Copy link';

  @override
  String get shareLinkCopied => 'Link copied';

  @override
  String get shareLinkHint =>
      'The recipe is part of the link. In another BrewList, paste it under “Import recipes”.';

  @override
  String get shareSchema => 'Recipe apps (schema.org)';

  @override
  String get shareSchemaHint =>
      'JSON for Mealie, Nextcloud Cookbook, Tandoor and others';

  @override
  String get shareTandoor => 'Tandoor export';

  @override
  String get shareTandoorHint => 'ZIP for Tandoor’s file import';

  @override
  String get shareBrewList => 'BrewList file';

  @override
  String get shareBrewListHint => 'To keep or to use in another BrewList';

  @override
  String get importTitle => 'Import recipes';

  @override
  String get importHint =>
      'From BrewList, Tandoor, Mealie, Nextcloud Cookbook or the source code of a recipe page.';

  @override
  String get importPaste => 'Paste a BrewList link, JSON or HTML';

  @override
  String get importChooseFile => 'Choose file (JSON, HTML, ZIP)';

  @override
  String get importPreview => 'Preview';

  @override
  String importSave(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add $count recipes',
      one: 'Add recipe',
    );
    return '$_temp0';
  }

  @override
  String importDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recipes added',
      one: 'Recipe added',
    );
    return '$_temp0';
  }

  @override
  String get importNothingFound => 'No readable recipe was found in there.';

  @override
  String get importWarnDose => 'No coffee dose found, assumed 15 g';

  @override
  String get importWarnWater => 'No water amount found';

  @override
  String get importWarnTimes => 'Steps without a time were set to 30 s';

  @override
  String get importWarnMethod => 'Method not recognised';

  @override
  String get roastersAdd => 'Add roaster';

  @override
  String get roastersTitle => 'Roasters & origins';

  @override
  String get roastersRoaster => 'Roaster';

  @override
  String get roastersSelectPrompt => 'Select a roaster';

  @override
  String get roastersTabMap => 'Map';

  @override
  String get roastersTabList => 'List';

  @override
  String get roastersSearchHint => 'Search roaster or city…';

  @override
  String get roastersShowDistance => 'Show distance';

  @override
  String get roastersEmpty => 'No roasters';

  @override
  String get roastersNotFound => 'Roaster not found';

  @override
  String roastersDeleteConfirmTitle(String name) {
    return 'Delete “$name”?';
  }

  @override
  String get roastersDeleteConfirmMessage => 'Linked coffees are kept.';

  @override
  String get roastersDeleted => 'Roaster deleted';

  @override
  String get roastersLocationUnknown => 'Location unknown';

  @override
  String get roastersPhilosophy => 'Philosophy';

  @override
  String roastersMyCoffees(String count) {
    return 'My coffees ($count)';
  }

  @override
  String get roastersNoCoffees => 'No coffees from this roaster yet.';

  @override
  String get roastersFilterBeans => 'Filter beans from this roaster';

  @override
  String get roastersEditTitle => 'Edit roaster';

  @override
  String roastersSaved(String name) {
    return 'Roaster “$name” saved';
  }

  @override
  String get roastersNameLabel => 'Name *';

  @override
  String get roastersNameRequired => 'Please enter a name';

  @override
  String get roastersCity => 'City';

  @override
  String get roastersCountry => 'Country';

  @override
  String get roastersFocus => 'Focus';

  @override
  String get roastersFocusHint => 'e.g. Specializes in light roasts';

  @override
  String get roastersWebsite => 'Website';

  @override
  String get roastersSectionLocation => 'Location';

  @override
  String get roastersMapHint => 'Tap the map to set the coordinates.';

  @override
  String get roastersLatitude => 'Latitude';

  @override
  String get roastersLongitude => 'Longitude';

  @override
  String get roastersSectionPhoto => 'Photo';

  @override
  String get roastersPickPhoto => 'Choose photo';

  @override
  String get roastersReplacePhoto => 'Replace photo';

  @override
  String get roastersMapAttribution => '© OpenStreetMap contributors';

  @override
  String get roastersZoomIn => 'Zoom in';

  @override
  String get roastersZoomOut => 'Zoom out';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsShoppingTitle => 'Shopping list';

  @override
  String get settingsShoppingSubtitle => 'Coffees marked for reorder';

  @override
  String get settingsShoppingAddTitle => 'Add to shopping list';

  @override
  String get settingsShoppingCoffeeLabel => 'Coffee *';

  @override
  String get settingsShoppingRoasterLabel => 'Roaster';

  @override
  String get settingsShoppingBagSizeLabel => 'Bag size';

  @override
  String settingsToStockTitle(String name) {
    return 'Move “$name” to stock';
  }

  @override
  String settingsToStockMessage(String grams) {
    return 'Create a new $grams g bag as “In stock”.';
  }

  @override
  String get settingsToStockPriceLabel => 'Price (optional)';

  @override
  String get settingsToStockConfirm => 'Apply';

  @override
  String settingsToStockDone(String name) {
    return '“$name” added to stock';
  }

  @override
  String get settingsShoppingEmpty =>
      'The shopping list is empty. Add finished bags from the shelf with “Reorder”.';

  @override
  String get settingsShoppingToStockTooltip => 'Add as new stock';

  @override
  String get settingsShoppingAddButton => 'Add item';

  @override
  String get settingsEquipmentTitle => 'Equipment & sources';

  @override
  String get settingsEquipmentSubtitle =>
      'Defaults for new brews, shared across all devices';

  @override
  String get settingsSaved => 'Settings saved';

  @override
  String get settingsDefaultGrinder => 'Default grinder';

  @override
  String get settingsDefaultGrinderHint => 'e.g. Comandante C40';

  @override
  String get settingsDefaultMethod => 'Default method';

  @override
  String get settingsDose => 'Dose';

  @override
  String get settingsRatio => 'Ratio 1:';

  @override
  String get settingsTemp => 'Temp.';

  @override
  String get settingsDataSources => 'Data sources';

  @override
  String get settingsServerUrl => 'PocketBase URL';

  @override
  String settingsServerUrlHint(String origin) {
    return 'empty = $origin';
  }

  @override
  String get settingsServerUrlHelper =>
      'Applies to this device only. Leave empty when the app is served through Nginx.';

  @override
  String get settingsExternalApi => 'External coffee API (optional)';

  @override
  String settingsExternalApiHint(String q) {
    return 'https://…/coffees?search=$q';
  }

  @override
  String settingsExternalApiHelper(String q) {
    return '$q = search term. Without a URL, the local list is used.';
  }

  @override
  String get settingsTiles => 'Map tiles';

  @override
  String get settingsTilesHelper => 'Default: OpenStreetMap';

  @override
  String get settingsLanguageTitle => 'Sprache / Language';

  @override
  String get settingsLanguageSubtitle => 'Interface language and appearance';

  @override
  String get settingsLanguageLabel => 'Language';

  @override
  String settingsLanguageSystem(String language) {
    return 'System ($language)';
  }

  @override
  String get settingsExportTitle => 'Data export';

  @override
  String get settingsExportSubtitle => 'Backup and spreadsheets for Excel/Calc';

  @override
  String get settingsExportFileBrews => 'brews';

  @override
  String get settingsExportFileCoffees => 'coffees';

  @override
  String settingsExportFailed(String error) {
    return 'Export failed: $error';
  }

  @override
  String get settingsPresetsComplete => 'All preset recipes are present';

  @override
  String settingsPresetsRestored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count preset recipes restored',
      one: '1 preset recipe restored',
    );
    return '$_temp0';
  }

  @override
  String get settingsDemoConfirmTitle => 'Load demo data?';

  @override
  String get settingsDemoConfirmMessage =>
      'Creates 6 sample coffees and 40 brews. You can delete them individually afterwards.';

  @override
  String get settingsDemoConfirmOk => 'Load';

  @override
  String get settingsDemoLoading => 'Creating demo data…';

  @override
  String get settingsDemoDone => 'Demo data created';

  @override
  String get settingsExportBrews => 'Brews (.csv)';

  @override
  String get settingsExportCoffees => 'Coffees (.csv)';

  @override
  String get settingsExportCsvHint =>
      'CSV: UTF-8 with BOM, comma-separated with decimal point – opens directly in Excel.';

  @override
  String get settingsRestorePresets => 'Restore preset recipes';

  @override
  String get settingsLoadDemo => 'Load demo data';

  @override
  String get settingsSystemTitle => 'System status';

  @override
  String get settingsConnected => 'Connected';

  @override
  String get settingsUnreachable => 'Unreachable';

  @override
  String get settingsStatusError => 'Error';

  @override
  String get settingsBluetooth => 'Web Bluetooth (scale)';

  @override
  String get settingsAvailable => 'Available';

  @override
  String get settingsUnavailable => 'Not available';

  @override
  String get settingsAppVersion => 'App version';

  @override
  String get settingsCheckAgain => 'Check again';

  @override
  String get settingsAppearanceLabel => 'Appearance';

  @override
  String get settingsAppearanceSystem => 'System';

  @override
  String get settingsAppearanceLight => 'Light';

  @override
  String get settingsAppearanceDark => 'Dark';

  @override
  String settingsAppearanceSystemHint(String mode) {
    return 'Follows your device setting (currently: $mode).';
  }

  @override
  String get settingsBackupCreate => 'Download backup (with photos)';

  @override
  String get settingsBackupCreating => 'Creating backup …';

  @override
  String settingsBackupCreated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Backup with $count photos created',
      one: 'Backup with 1 photo created',
      zero: 'Backup created',
    );
    return '$_temp0';
  }

  @override
  String get settingsRestore => 'Restore backup';

  @override
  String get settingsRestoreTitle => 'Restore backup?';

  @override
  String settingsRestoreContent(
    String date,
    String coffees,
    String brews,
    String recipes,
    String photos,
  ) {
    return 'Backup from $date: $coffees coffees, $brews brews, $recipes recipes, $photos photos.';
  }

  @override
  String get settingsRestoreMerge => 'Merge';

  @override
  String get settingsRestoreMergeHint =>
      'Matching entries are overwritten, newer ones are kept.';

  @override
  String get settingsRestoreReplace => 'Replace everything';

  @override
  String get settingsRestoreReplaceHint =>
      'Deletes everything that is not in the backup.';

  @override
  String get settingsRestoreConfirm => 'Restore';

  @override
  String get settingsRestoreRunning => 'Restoring backup …';

  @override
  String settingsRestoreDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries restored',
      one: '1 entry restored',
    );
    return '$_temp0';
  }

  @override
  String settingsRestoreImagesFailed(String count, String failed) {
    return '$count entries restored, $failed photos could not be uploaded.';
  }

  @override
  String settingsRestoreFailed(String error) {
    return 'Restore failed, nothing was changed: $error';
  }

  @override
  String get settingsRestoreInvalid => 'This is not a BrewList backup.';

  @override
  String get settingsSavedLocally =>
      'Saved on this device only, the server cannot be reached.';

  @override
  String sharedStarsHalf(String value) {
    return '$value stars';
  }

  @override
  String sharedStars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stars',
      one: '1 star',
    );
    return '$_temp0';
  }

  @override
  String sharedFreshnessTooltip(String days) {
    return 'Roast date is more than $days days ago';
  }

  @override
  String sharedFreshnessBadge(String days) {
    return '> $days days';
  }

  @override
  String get sharedNoConnectionTitle => 'No connection to the server';

  @override
  String sharedNoConnectionMessage(String url) {
    return 'PocketBase at $url is not reachable. Is the backend container running? You can change the server URL in the settings.';
  }

  @override
  String get sharedRequired => 'Required';

  @override
  String get sharedInvalidNumber => 'Invalid number';

  @override
  String sharedMin(String value) {
    return 'At least $value';
  }

  @override
  String sharedMax(String value) {
    return 'At most $value';
  }

  @override
  String get sharedDatePickerHelp => 'Date';

  @override
  String get sharedClear => 'Clear';

  @override
  String get sharedTagHint => 'Type a note and press Enter';

  @override
  String get sharedNavMore => 'More';

  @override
  String get timerTitle => 'Brew assistant';

  @override
  String get timerSubtitle =>
      'Pick a recipe, start the timer, follow the steps.';

  @override
  String get timerSteps => 'Steps';

  @override
  String get timerStepGuide => 'Step guide';

  @override
  String get timerFreeModeHint =>
      'Free mode: the timer counts up without step targets.';

  @override
  String get timerStatusRunning => 'Running';

  @override
  String get timerStatusPaused => 'Paused';

  @override
  String get timerStatusReady => 'Ready';

  @override
  String get timerStatusDone => 'Done';

  @override
  String get timerCoffee => 'Coffee';

  @override
  String get timerSelectCoffee => '– Select coffee –';

  @override
  String get timerCoffeeInStock => 'In stock';

  @override
  String get timerRecipe => 'Recipe';

  @override
  String get timerFreeMode => 'Free mode (no steps)';

  @override
  String get timerMethod => 'Method';

  @override
  String get timerDose => 'Dose';

  @override
  String get timerRatio => 'Ratio';

  @override
  String get timerWater => 'Water';

  @override
  String get timerTemperature => 'Temperature';

  @override
  String get timerBloom => 'Bloom';

  @override
  String timerDecrease(String label) {
    return 'Decrease $label';
  }

  @override
  String timerIncrease(String label) {
    return 'Increase $label';
  }

  @override
  String timerPhaseWater(String add, String target) {
    return '+$add g → target $target g';
  }

  @override
  String timerPhaseNoWater(String seconds) {
    return 'No water · $seconds s';
  }

  @override
  String timerSemantics(String elapsed) {
    return 'Timer $elapsed';
  }

  @override
  String timerSemanticsOfTotal(String elapsed, String total) {
    return 'Timer $elapsed of $total';
  }

  @override
  String get timerWeight => 'Weight';

  @override
  String get timerFlowRate => 'Flow rate';

  @override
  String get timerScale => 'Scale';

  @override
  String get timerTare => 'Tare';

  @override
  String get timerDisconnect => 'Disconnect';

  @override
  String get timerTargetWater => 'Target water';

  @override
  String get timerPhaseTarget => 'Step target';

  @override
  String get timerConnecting => 'Connecting…';

  @override
  String get timerConnectScale => 'Connect Bluetooth scale';

  @override
  String get timerManualMode =>
      'Manual mode – this browser doesn’t support Web Bluetooth (e.g. Safari/iPadOS).';

  @override
  String get timerPause => 'Pause';

  @override
  String get timerResume => 'Resume';

  @override
  String get timerStart => 'Start';

  @override
  String get timerReset => 'Reset';

  @override
  String get timerFinish => 'Finish & log';

  @override
  String timerNext(String seconds, String title) {
    return '$seconds s left → $title';
  }

  @override
  String get timerSoundOn => 'Turn sounds on';

  @override
  String get timerSoundOff => 'Turn sounds off';
}
