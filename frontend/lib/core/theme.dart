import 'dart:ui' show FontFeature, PointerDeviceKind;

import 'package:material_ui/material_ui.dart';

/// Eine vollständige Farbpalette. Es gibt eine helle und eine dunkle Variante.
class KPalette {
  const KPalette({
    required this.brightness,
    required this.background,
    required this.surface,
    required this.surfaceAlt,
    required this.sand,
    required this.copper,
    required this.copperLight,
    required this.copperTint,
    required this.text,
    required this.muted,
    required this.border,
    required this.negative,
    required this.positive,
    required this.warning,
    required this.disabledBg,
    required this.disabledFg,
    required this.hairline,
    required this.onCopper,
    required this.onText,
    required this.field,
    required this.selectedSurface,
    required this.zebra,
    required this.errorContainer,
    required this.shadow,
    required this.chart,
  });

  final Brightness brightness;
  final Color background, surface, surfaceAlt, sand;
  final Color copper, copperLight, copperTint;
  final Color text, muted, border;
  final Color negative, positive, warning;
  final Color disabledBg, disabledFg, hairline;

  /// Vordergrund auf Kupfer (Buttons, aktive Navigation).
  final Color onCopper;

  /// Vordergrund auf [text]-farbigen Flächen (z. B. aktiver Segment-Schalter).
  final Color onText;

  /// Füllung von Eingabefeldern und hellsten Flächen.
  final Color field;

  /// Hintergrund ausgewählter Karten.
  final Color selectedSurface;

  /// Jede zweite Zeile in Listen.
  final Color zebra;
  final Color errorContainer;

  /// Grundfarbe für Schatten.
  final Color shadow;
  final List<Color> chart;

  static const light = KPalette(
    brightness: Brightness.light,
    background: Color(0xFFF5EFE6), // warmes Beige
    surface: Color(0xFFFAF6F0), // helles Creme
    surfaceAlt: Color(0xFFEFE7DC), // getönte Flächen, Tabellenkopf
    sand: Color(0xFFEDE2D4), // Frische-Badge
    copper: Color(0xFFB86B43), // Akzent primär
    copperLight: Color(0xFFD49A7A), // Akzent sekundär
    copperTint: Color(0xFFF4E6DC), // Auswahl-Hintergrund
    text: Color(0xFF1A1A1A),
    muted: Color(0xFF5C554F),
    border: Color(0xFFE2D9CE),
    negative: Color(0xFF9B2C2C),
    positive: Color(0xFF3E7D4A),
    warning: Color(0xFFB7791F), // Ocker: Bestand knapp
    disabledBg: Color(0xFFE8E2DA),
    disabledFg: Color(0xFF7A746E),
    hairline: Color(0x1A2D1E14),
    onCopper: Color(0xFFFFFFFF),
    onText: Color(0xFFFFFFFF),
    field: Color(0xFFFFFFFF),
    selectedSurface: Color(0xFFFFFBF7),
    zebra: Color(0xFFF8F3EC),
    errorContainer: Color(0xFFF8EDEB),
    shadow: Color(0xFF2D1E14),
    // Abstufungen für Charts (Kupfer → Schwarz).
    chart: [
      Color(0xFFB86B43),
      Color(0xFFD49A7A),
      Color(0xFF7A4429),
      Color(0xFF1A1A1A),
      Color(0xFFE8C9B5),
      Color(0xFF5C554F),
      Color(0xFF9C8B7C),
    ],
  );

  /// Dunkel: warme Espresso-Töne statt neutralem Grau, Kupfer etwas heller
  /// für ausreichenden Kontrast (Text ≥ 4.5:1 auf allen Flächen).
  static const dark = KPalette(
    brightness: Brightness.dark,
    background: Color(0xFF17120F), // Espresso
    surface: Color(0xFF211A16), // Karten
    surfaceAlt: Color(0xFF2B231E),
    sand: Color(0xFF3A2E26),
    copper: Color(0xFFD9895C),
    copperLight: Color(0xFFE6AD8A),
    copperTint: Color(0xFF3B2A20),
    text: Color(0xFFF3ECE4),
    muted: Color(0xFFB8AA9D),
    border: Color(0xFF3D332C),
    negative: Color(0xFFEF8A7E),
    positive: Color(0xFF8CCB97),
    warning: Color(0xFFE9B04F),
    disabledBg: Color(0xFF2F2823),
    disabledFg: Color(0xFF8C8178),
    hairline: Color(0x1FFFFFFF),
    onCopper: Color(0xFF1A120D),
    onText: Color(0xFF17120F),
    field: Color(0xFF1B1512),
    selectedSurface: Color(0xFF2A211B),
    zebra: Color(0xFF1D1713),
    errorContainer: Color(0xFF3A201C),
    shadow: Color(0xFF000000),
    chart: [
      Color(0xFFD9895C),
      Color(0xFFE6AD8A),
      Color(0xFF9C5A36),
      Color(0xFFF3ECE4),
      Color(0xFF6E4A35),
      Color(0xFFB8AA9D),
      Color(0xFF7D6E62),
    ],
  );
}

/// Wählt die Palette aus der Einstellung (`system`, `light`, `dark`) und der
/// Helligkeit des Betriebssystems.
KPalette resolvePalette(String themeMode, Brightness system) => switch (themeMode) {
      'light' => KPalette.light,
      'dark' => KPalette.dark,
      _ => system == Brightness.dark ? KPalette.dark : KPalette.light,
    };

/// Zentrale Design-Tokens. Die Werte kommen aus der aktiven Palette
/// (hell oder dunkel), die beim Aufbau der App gesetzt wird.
abstract final class KColors {
  /// Aktive Palette. Wird vor dem Neuaufbau der App gesetzt.
  static KPalette palette = KPalette.light;
  static KPalette get _p => palette;
  static bool get isDark => _p.brightness == Brightness.dark;

  static Color get background => _p.background;
  static Color get surface => _p.surface;
  static Color get surfaceAlt => _p.surfaceAlt;
  static Color get sand => _p.sand;
  static Color get copper => _p.copper;
  static Color get copperLight => _p.copperLight;
  static Color get copperTint => _p.copperTint;
  static Color get text => _p.text;
  static Color get muted => _p.muted;
  static Color get border => _p.border;
  static Color get negative => _p.negative;
  static Color get positive => _p.positive;
  static Color get warning => _p.warning;
  static Color get disabledBg => _p.disabledBg;
  static Color get disabledFg => _p.disabledFg;
  static Color get hairline => _p.hairline;
  static Color get onCopper => _p.onCopper;
  static Color get onText => _p.onText;
  static Color get field => _p.field;
  static Color get selectedSurface => _p.selectedSurface;
  static Color get zebra => _p.zebra;
  static List<Color> get chart => _p.chart;
}

/// Feste Radien-Stufen – nirgends eigene Werte verwenden:
/// - [surface] 8: Karten, Panels, Dialoge, Menüs, Sheets, Navigations-Indikator
/// - [control] 4: Buttons, Eingabefelder, Segment-Schalter, Checkboxen, Tooltips
/// - [pill]: Chips und Tags (Filter, Methoden, Aromen, Rezept-Tags)
abstract final class KRadius {
  static const surface = 8.0;
  static const control = 4.0;
  static const pill = 999.0;
  static final surfaceBr = BorderRadius.circular(surface);
  static final controlBr = BorderRadius.circular(control);
  static final pillBr = BorderRadius.circular(pill);
}

abstract final class KShadow {
  // Im Dunkeln sind Schatten kaum sichtbar → etwas kräftiger.
  static double get _k => KColors.isDark ? 3 : 1;
  static List<BoxShadow> get card => [
        BoxShadow(color: KColors.palette.shadow.withValues(alpha: 0.06 * _k), blurRadius: 2, offset: const Offset(0, 1)),
        BoxShadow(color: KColors.palette.shadow.withValues(alpha: 0.04 * _k), blurRadius: 10, offset: const Offset(0, 4)),
      ];
  static List<BoxShadow> get pressed => [
        BoxShadow(color: KColors.palette.shadow.withValues(alpha: 0.08 * _k), blurRadius: 1, offset: const Offset(0, 1)),
      ];
}

/// Ziffern fester Breite für Mengen, Zeiten und Preise.
const tabular = [FontFeature.tabularFigures()];

class AppTheme {
  static ThemeData light() => build(KPalette.light);
  static ThemeData dark() => build(KPalette.dark);

  /// Baut das Theme für eine Palette und setzt sie als aktive Palette.
  static ThemeData build(KPalette palette) {
    KColors.palette = palette;
    final scheme = ColorScheme(
      brightness: palette.brightness,
      primary: KColors.copper,
      onPrimary: KColors.onCopper,
      primaryContainer: KColors.copperTint,
      onPrimaryContainer: KColors.text,
      secondary: KColors.copperLight,
      onSecondary: KColors.text,
      secondaryContainer: KColors.sand,
      onSecondaryContainer: KColors.text,
      tertiary: KColors.text,
      onTertiary: KColors.onText,
      tertiaryContainer: KColors.surfaceAlt,
      onTertiaryContainer: KColors.text,
      error: KColors.negative,
      onError: KColors.onText,
      errorContainer: palette.errorContainer,
      onErrorContainer: KColors.negative,
      surface: KColors.surface,
      onSurface: KColors.text,
      onSurfaceVariant: KColors.muted,
      surfaceDim: KColors.background,
      surfaceBright: KColors.surface,
      surfaceContainerLowest: KColors.field,
      surfaceContainerLow: KColors.surface,
      surfaceContainer: KColors.background,
      surfaceContainerHigh: KColors.surfaceAlt,
      surfaceContainerHighest: KColors.sand,
      outline: KColors.border,
      outlineVariant: KColors.border,
      shadow: palette.shadow,
      scrim: Colors.black,
      inverseSurface: KColors.text,
      onInverseSurface: KColors.surface,
      inversePrimary: KColors.copperLight,
      surfaceTint: Colors.transparent,
    );

    final base = ThemeData(
      useMaterial3: true,
      fontFamily: 'Inter',
      colorScheme: scheme,
      scaffoldBackgroundColor: KColors.background,
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      splashFactory: InkSparkle.splashFactory,
    );

    final text = base.textTheme.apply(
      bodyColor: KColors.text,
      displayColor: KColors.text,
    );

    final controlShape = RoundedRectangleBorder(borderRadius: KRadius.controlBr);

    return base.copyWith(
      textTheme: text.copyWith(
        headlineMedium: text.headlineMedium?.copyWith(fontSize: 28, fontWeight: FontWeight.w700),
        headlineSmall: text.headlineSmall?.copyWith(fontSize: 22, fontWeight: FontWeight.w700),
        titleLarge: text.titleLarge?.copyWith(fontSize: 18, fontWeight: FontWeight.w700),
        titleMedium: text.titleMedium?.copyWith(fontSize: 16, fontWeight: FontWeight.w600),
        bodyLarge: text.bodyLarge?.copyWith(fontSize: 16),
        bodyMedium: text.bodyMedium?.copyWith(fontSize: 14.5),
        bodySmall: text.bodySmall?.copyWith(fontSize: 13, color: KColors.muted),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: KColors.background,
        foregroundColor: KColors.text,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: KColors.text),
      ),
      cardTheme: CardThemeData(
        color: KColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: KRadius.surfaceBr,
          side: BorderSide(color: KColors.border),
        ),
      ),
      dividerTheme: DividerThemeData(color: KColors.border, thickness: 1, space: 1),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: KColors.copper,
          foregroundColor: KColors.onCopper,
          disabledBackgroundColor: KColors.disabledBg,
          disabledForegroundColor: KColors.disabledFg,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: controlShape,
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ).copyWith(
          // Leichte obere Innenkante + warmer Schatten für Haupt-CTAs.
          elevation: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.disabled) ? 0 : (s.contains(WidgetState.pressed) ? 0.5 : 1),
          ),
          shadowColor: WidgetStatePropertyAll(palette.shadow.withValues(alpha: 0.33)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: KColors.copper,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          side: BorderSide(color: KColors.copper),
          shape: controlShape,
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: KColors.copper,
          minimumSize: const Size(48, 48),
          shape: controlShape,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: KColors.text,
          minimumSize: const Size(48, 48),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: KColors.copper,
        foregroundColor: KColors.onCopper,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: KRadius.surfaceBr),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: KColors.surface,
        selectedColor: KColors.copperTint,
        disabledColor: KColors.disabledBg,
        side: BorderSide(color: KColors.border),
        shape: RoundedRectangleBorder(borderRadius: KRadius.pillBr),
        labelStyle: TextStyle(color: KColors.text, fontSize: 13.5, fontWeight: FontWeight.w500),
        checkmarkColor: KColors.copper,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        showCheckmark: false,
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: KColors.copper,
        inactiveTrackColor: KColors.border,
        thumbColor: KColors.copper,
        overlayColor: KColors.copper.withValues(alpha: 0.16),
        valueIndicatorColor: KColors.text,
        trackHeight: 6,
        showValueIndicator: ShowValueIndicator.onDrag,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: KColors.field,
        isDense: false,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        labelStyle: TextStyle(color: KColors.muted),
        floatingLabelStyle: TextStyle(color: KColors.copper),
        border: OutlineInputBorder(
          borderRadius: KRadius.controlBr,
          borderSide: BorderSide(color: KColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: KRadius.controlBr,
          borderSide: BorderSide(color: KColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: KRadius.controlBr,
          borderSide: BorderSide(color: KColors.copper, width: 2),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: KColors.surface,
        indicatorColor: KColors.copper,
        selectedIconTheme: IconThemeData(color: KColors.onCopper),
        unselectedIconTheme: IconThemeData(color: KColors.text),
        selectedLabelTextStyle: TextStyle(color: KColors.copper, fontWeight: FontWeight.w600, fontSize: 12.5),
        unselectedLabelTextStyle: TextStyle(color: KColors.text, fontSize: 12.5),
        labelType: NavigationRailLabelType.all,
        indicatorShape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(KRadius.surface))),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: KColors.surface,
        indicatorColor: KColors.copper,
        height: 68,
        elevation: 0,
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(color: s.contains(WidgetState.selected) ? KColors.onCopper : KColors.text),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => TextStyle(
            fontSize: 11.5,
            color: s.contains(WidgetState.selected) ? KColors.copper : KColors.text,
            fontWeight: s.contains(WidgetState.selected) ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
        indicatorShape: RoundedRectangleBorder(borderRadius: KRadius.surfaceBr),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(48, 44)),
          shape: WidgetStatePropertyAll(controlShape),
          side: WidgetStatePropertyAll(BorderSide(color: KColors.border)),
          backgroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? KColors.text : KColors.surface,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? KColors.onText : KColors.text,
          ),
          iconColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? KColors.copperLight : KColors.text,
          ),
        ),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: KColors.copper,
        unselectedLabelColor: KColors.muted,
        indicatorColor: KColors.copper,
        dividerColor: KColors.border,
        labelStyle: TextStyle(fontWeight: FontWeight.w600),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? KColors.onCopper : KColors.muted,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? KColors.copper : KColors.border,
        ),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? KColors.copper : Colors.transparent,
        ),
        side: BorderSide(color: KColors.muted, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: KRadius.controlBr),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: KColors.copper,
        linearTrackColor: KColors.border,
        circularTrackColor: KColors.border,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: KColors.text,
        contentTextStyle: TextStyle(color: KColors.surface, fontSize: 14.5),
        actionTextColor: KColors.copperLight,
        shape: RoundedRectangleBorder(borderRadius: KRadius.surfaceBr),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: KColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: KRadius.surfaceBr),
      ),
      // Alle Radien kommen aus KRadius – keine Material-Standardwerte (28 px
      // bei Sheets/Date-Picker, eckige Dropdown-Menüs) mischen sich darunter.
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: KColors.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(KRadius.surface))),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: KColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: KRadius.surfaceBr),
        dayShape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: KRadius.controlBr)),
        yearShape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: KRadius.controlBr)),
      ),
      timePickerTheme: TimePickerThemeData(
        backgroundColor: KColors.surface,
        shape: RoundedRectangleBorder(borderRadius: KRadius.surfaceBr),
        hourMinuteShape: RoundedRectangleBorder(borderRadius: KRadius.controlBr),
        dayPeriodShape: RoundedRectangleBorder(borderRadius: KRadius.controlBr),
      ),
      menuTheme: MenuThemeData(
        style: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(KColors.surface),
          surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
          shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: KRadius.surfaceBr)),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: KColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: KRadius.surfaceBr),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: KColors.text,
        minTileHeight: 52,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(color: KColors.text, borderRadius: KRadius.controlBr),
        textStyle: TextStyle(color: KColors.surface, fontSize: 12.5),
      ),
    );
  }
}

/// Ziehen-Scrollen mit jedem Eingabegerät (Maus, Touch, Stift, Trackpad).
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => PointerDeviceKind.values.toSet();
}
