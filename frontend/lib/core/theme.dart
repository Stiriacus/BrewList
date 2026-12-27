import 'dart:ui' show FontFeature, PointerDeviceKind;

import 'package:material_ui/material_ui.dart';

/// Zentrale Design-Tokens: Farben (Beige / Kupfer / Schwarz).
abstract final class KColors {
  static const background = Color(0xFFF5EFE6); // warmes Beige
  static const surface = Color(0xFFFAF6F0); // helles Creme
  static const surfaceAlt = Color(0xFFEFE7DC); // getönte Flächen, Tabellenkopf
  static const sand = Color(0xFFEDE2D4); // Frische-Badge
  static const copper = Color(0xFFB86B43); // Akzent primär
  static const copperLight = Color(0xFFD49A7A); // Akzent sekundär
  static const copperTint = Color(0xFFF4E6DC); // Auswahl-Hintergrund
  static const text = Color(0xFF1A1A1A);
  static const muted = Color(0xFF5C554F);
  static const border = Color(0xFFE2D9CE);
  static const negative = Color(0xFF9B2C2C);
  static const positive = Color(0xFF3E7D4A);
  static const warning = Color(0xFFB7791F); // Ocker: Bestand knapp
  static const disabledBg = Color(0xFFE8E2DA);
  static const disabledFg = Color(0xFF7A746E);
  static const hairline = Color(0x1A2D1E14);

  /// Abstufungen für Charts (Kupfer → Schwarz).
  static const chart = [
    Color(0xFFB86B43),
    Color(0xFFD49A7A),
    Color(0xFF7A4429),
    Color(0xFF1A1A1A),
    Color(0xFFE8C9B5),
    Color(0xFF5C554F),
    Color(0xFF9C8B7C),
  ];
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
  static const card = [
    BoxShadow(color: Color(0x0F2D1E14), blurRadius: 2, offset: Offset(0, 1)),
    BoxShadow(color: Color(0x0A2D1E14), blurRadius: 10, offset: Offset(0, 4)),
  ];
  static const pressed = [
    BoxShadow(color: Color(0x142D1E14), blurRadius: 1, offset: Offset(0, 1)),
  ];
}

/// Ziffern fester Breite für Mengen, Zeiten und Preise.
const tabular = [FontFeature.tabularFigures()];

class AppTheme {
  static ThemeData light() {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: KColors.copper,
      onPrimary: Colors.white,
      primaryContainer: KColors.copperTint,
      onPrimaryContainer: KColors.text,
      secondary: KColors.copperLight,
      onSecondary: KColors.text,
      secondaryContainer: KColors.sand,
      onSecondaryContainer: KColors.text,
      tertiary: KColors.text,
      onTertiary: Colors.white,
      tertiaryContainer: KColors.surfaceAlt,
      onTertiaryContainer: KColors.text,
      error: KColors.negative,
      onError: Colors.white,
      errorContainer: Color(0xFFF8EDEB),
      onErrorContainer: KColors.negative,
      surface: KColors.surface,
      onSurface: KColors.text,
      onSurfaceVariant: KColors.muted,
      surfaceDim: KColors.background,
      surfaceBright: KColors.surface,
      surfaceContainerLowest: Colors.white,
      surfaceContainerLow: KColors.surface,
      surfaceContainer: KColors.background,
      surfaceContainerHigh: KColors.surfaceAlt,
      surfaceContainerHighest: KColors.sand,
      outline: KColors.border,
      outlineVariant: KColors.border,
      shadow: Color(0xFF2D1E14),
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
      appBarTheme: const AppBarTheme(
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
          side: const BorderSide(color: KColors.border),
        ),
      ),
      dividerTheme: const DividerThemeData(color: KColors.border, thickness: 1, space: 1),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: KColors.copper,
          foregroundColor: Colors.white,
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
          shadowColor: const WidgetStatePropertyAll(Color(0x552D1E14)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: KColors.copper,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          side: const BorderSide(color: KColors.copper),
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
        foregroundColor: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: KRadius.surfaceBr),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: KColors.surface,
        selectedColor: KColors.copperTint,
        disabledColor: KColors.disabledBg,
        side: const BorderSide(color: KColors.border),
        shape: RoundedRectangleBorder(borderRadius: KRadius.pillBr),
        labelStyle: const TextStyle(color: KColors.text, fontSize: 13.5, fontWeight: FontWeight.w500),
        checkmarkColor: KColors.copper,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        showCheckmark: false,
      ),
      sliderTheme: const SliderThemeData(
        activeTrackColor: KColors.copper,
        inactiveTrackColor: KColors.border,
        thumbColor: KColors.copper,
        overlayColor: Color(0x29B86B43),
        valueIndicatorColor: KColors.text,
        trackHeight: 6,
        showValueIndicator: ShowValueIndicator.onDrag,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        isDense: false,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        labelStyle: const TextStyle(color: KColors.muted),
        floatingLabelStyle: const TextStyle(color: KColors.copper),
        border: OutlineInputBorder(
          borderRadius: KRadius.controlBr,
          borderSide: const BorderSide(color: KColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: KRadius.controlBr,
          borderSide: const BorderSide(color: KColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: KRadius.controlBr,
          borderSide: const BorderSide(color: KColors.copper, width: 2),
        ),
      ),
      navigationRailTheme: const NavigationRailThemeData(
        backgroundColor: KColors.surface,
        indicatorColor: KColors.copper,
        selectedIconTheme: IconThemeData(color: Colors.white),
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
          (s) => IconThemeData(color: s.contains(WidgetState.selected) ? Colors.white : KColors.text),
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
          side: const WidgetStatePropertyAll(BorderSide(color: KColors.border)),
          backgroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? KColors.text : KColors.surface,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? Colors.white : KColors.text,
          ),
          iconColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? KColors.copperLight : KColors.text,
          ),
        ),
      ),
      tabBarTheme: const TabBarThemeData(
        labelColor: KColors.copper,
        unselectedLabelColor: KColors.muted,
        indicatorColor: KColors.copper,
        dividerColor: KColors.border,
        labelStyle: TextStyle(fontWeight: FontWeight.w600),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? Colors.white : KColors.muted,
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
        side: const BorderSide(color: KColors.muted, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: KRadius.controlBr),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: KColors.copper,
        linearTrackColor: KColors.border,
        circularTrackColor: KColors.border,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: KColors.text,
        contentTextStyle: const TextStyle(color: KColors.surface, fontSize: 14.5),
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
      bottomSheetTheme: const BottomSheetThemeData(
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
          backgroundColor: const WidgetStatePropertyAll(KColors.surface),
          surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
          shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: KRadius.surfaceBr)),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: KColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: KRadius.surfaceBr),
      ),
      listTileTheme: const ListTileThemeData(
        iconColor: KColors.text,
        minTileHeight: 52,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(color: KColors.text, borderRadius: KRadius.controlBr),
        textStyle: const TextStyle(color: KColors.surface, fontSize: 12.5),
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
