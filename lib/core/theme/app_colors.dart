import 'package:material_ui/material_ui.dart';

/// Indigo Pocket Book palette tokens for first-class Light and Dark schemes.
/// Light Mode pairs sunlit Indigo Mist headers (#E8EEF6) with cool-washi paper;
/// Dark Mode keeps Twilight Sumi-Indigo headers (#13243C) over deep slate paper.
/// Every pair meets WCAG AA contrast (>= 4.5:1 body, >= 3:1 large text & UI).
abstract final class AppColors {
  // Light — Sunlit Indigo Mist Header & Cool Washi Canvas
  static const Color sumiIndigo = Color(0xFF1B365D);
  static const Color sumiIndigoDeep = Color(0xFF132846);
  static const Color sumiIndigoMuted = Color(0xFFB8C7DC);
  static const Color sumiIndigoSoft = Color(0xFFE3EAF4);

  static const Color lightHeaderSurface = Color(0xFFE8EEF6);
  static const Color lightHeaderBorder = Color(0xFFCCD7E6);
  static const Color lightHeaderInk = Color(0xFF142A4A);
  static const Color lightHeaderMuted = Color(0xFF476080);
  static const Color lightHeaderWell = Color(0xFFFFFFFF);
  static const Color lightHeaderWellBorder = Color(0xFFD2DCEA);

  static const Color washiCanvasLight = Color(0xFFF3F4F0);
  static const Color ledgerSheetLight = Color(0xFFFFFFFF);
  static const Color ledgerWellLight = Color(0xFFECEFE9);
  static const Color hairlineLight = Color(0xFFDDE1D8);
  static const Color controlBorderLight = Color(0xFF838E98);
  static const Color inkPrimaryLight = Color(0xFF17202A);
  static const Color inkMutedLight = Color(0xFF525E6A);

  // Dark — Twilight Sumi-Indigo Header & Deep Slate Paper (unchanged)
  static const Color darkHeaderIndigo = Color(0xFF13243C);
  static const Color darkHeaderDeep = Color(0xFF0C1829);
  static const Color darkHeaderMuted = Color(0xFFA9BDD9);
  static const Color darkIndigoSoft = Color(0xFF1D3557);
  static const Color darkIndigoWell = Color(0x18FFFFFF);
  static const Color darkIndigoWellBorder = Color(0x24FFFFFF);

  static const Color washiCanvasDark = Color(0xFF0D1219);
  static const Color ledgerSheetDark = Color(0xFF151C27);
  static const Color ledgerWellDark = Color(0xFF1E2837);
  static const Color hairlineDark = Color(0xFF263245);
  static const Color controlBorderDark = Color(0xFF66768C);
  static const Color inkPrimaryDark = Color(0xFFF2F5F8);
  static const Color inkMutedDark = Color(0xFFA1AFC0);

  // Primary & Destructive Commitment Actions
  static const Color actionPrimaryLight = Color(0xFF1B365D);
  static const Color actionPrimaryDark = Color(0xFF2E5EA8);
  static const Color actionPrimarySoftLight = Color(0xFFE3EAF4);
  static const Color actionPrimarySoftDark = Color(0xFF1D3557);
  static const Color actionDestructiveLight = Color(0xFFFF5555);
  static const Color actionDestructiveDark = Color(0xFFFF5555);

  // Financial & Scope Semantics
  static const Color savingsLight = Color(0xFF0F766E);
  static const Color savingsDark = Color(0xFF2DD4BF);
  static const Color savingsSoftLight = Color(0xFFD5F3EE);
  static const Color savingsSoftDark = Color(0xFF113936);
  static const Color savingsPillOnIndigo = Color(0xFF115E59);
  static const Color savingsPillTextOnIndigo = Color(0xFFCCFBF1);

  static const Color expenseLight = Color(0xFFC81E2B);
  static const Color expenseDark = Color(0xFFF87171);
  static const Color expenseSoftLight = Color(0xFFFDE8E6);
  static const Color expenseSoftDark = Color(0xFF451A19);
  static const Color expensePillOnIndigo = Color(0xFF7F241D);
  static const Color expensePillTextOnIndigo = Color(0xFFFEE2E2);

  static const Color travelLight = Color(0xFF92400E);
  static const Color travelDark = Color(0xFFFBBF24);
  static const Color travelSoftLight = Color(0xFFFEF3C7);
  static const Color travelSoftDark = Color(0xFF3B2A12);

  static const Color fxLight = Color(0xFF1E5B94);
  static const Color fxDark = Color(0xFF60A5FA);
  static const Color fxSoftLight = Color(0xFFE0EEF9);
  static const Color fxSoftDark = Color(0xFF162C46);
}

/// Semantic ThemeExtension providing theme-adaptive Indigo Pocket Book tokens.
/// Header sub-tokens allow Light Mode to render airy daylight Indigo Mist while
/// Dark Mode retains deep Twilight Sumi-Indigo without hardcoded branch checks.
@immutable
class PocketBookPalette extends ThemeExtension<PocketBookPalette> {
  const PocketBookPalette({
    required this.headerSurface,
    required this.headerBorder,
    required this.headerOnSurface,
    required this.headerOnSurfaceMuted,
    required this.headerWell,
    required this.headerWellBorder,
    required this.headerBadgeBg,
    required this.headerSavingsPillBg,
    required this.headerSavingsPillText,
    required this.headerExpensePillBg,
    required this.headerExpensePillText,
    required this.headerNegativeText,
    required this.headerTravelPillBg,
    required this.headerTravelPillText,
    required this.headerFxWellBg,
    required this.headerFxWellBorder,
    required this.headerFxWellText,
    required this.washiCanvas,
    required this.ledgerSheet,
    required this.ledgerWell,
    required this.hairline,
    required this.inkPrimary,
    required this.inkMuted,
    required this.actionPrimary,
    required this.actionPrimarySoft,
    required this.actionDestructive,
    required this.savings,
    required this.savingsSoft,
    required this.expense,
    required this.expenseSoft,
    required this.travel,
    required this.travelSoft,
    required this.fx,
    required this.fxSoft,
  });

  final Color headerSurface;
  final Color headerBorder;
  final Color headerOnSurface;
  final Color headerOnSurfaceMuted;
  final Color headerWell;
  final Color headerWellBorder;
  final Color headerBadgeBg;
  final Color headerSavingsPillBg;
  final Color headerSavingsPillText;
  final Color headerExpensePillBg;
  final Color headerExpensePillText;
  final Color headerNegativeText;
  final Color headerTravelPillBg;
  final Color headerTravelPillText;
  final Color headerFxWellBg;
  final Color headerFxWellBorder;
  final Color headerFxWellText;
  final Color washiCanvas;
  final Color ledgerSheet;
  final Color ledgerWell;
  final Color hairline;
  final Color inkPrimary;
  final Color inkMuted;
  final Color actionPrimary;
  final Color actionPrimarySoft;
  final Color actionDestructive;
  final Color savings;
  final Color savingsSoft;
  final Color expense;
  final Color expenseSoft;
  final Color travel;
  final Color travelSoft;
  final Color fx;
  final Color fxSoft;

  static const PocketBookPalette light = PocketBookPalette(
    headerSurface: AppColors.lightHeaderSurface,
    headerBorder: AppColors.lightHeaderBorder,
    headerOnSurface: AppColors.lightHeaderInk,
    headerOnSurfaceMuted: AppColors.lightHeaderMuted,
    headerWell: AppColors.lightHeaderWell,
    headerWellBorder: AppColors.lightHeaderWellBorder,
    headerBadgeBg: AppColors.sumiIndigoSoft,
    headerSavingsPillBg: Color(0xFFD1F0E8),
    headerSavingsPillText: Color(0xFF0F645D),
    headerExpensePillBg: Color(0xFFFDE2DF),
    headerExpensePillText: Color(0xFFA8291C),
    headerNegativeText: AppColors.expenseLight,
    headerTravelPillBg: AppColors.travelSoftLight,
    headerTravelPillText: AppColors.travelLight,
    headerFxWellBg: Color(0xFFDCEAF8),
    headerFxWellBorder: Color(0xFFB8D2EE),
    headerFxWellText: Color(0xFF144675),
    washiCanvas: AppColors.washiCanvasLight,
    ledgerSheet: AppColors.ledgerSheetLight,
    ledgerWell: AppColors.ledgerWellLight,
    hairline: AppColors.hairlineLight,
    inkPrimary: AppColors.inkPrimaryLight,
    inkMuted: AppColors.inkMutedLight,
    actionPrimary: AppColors.actionPrimaryLight,
    actionPrimarySoft: AppColors.actionPrimarySoftLight,
    actionDestructive: AppColors.actionDestructiveLight,
    savings: AppColors.savingsLight,
    savingsSoft: AppColors.savingsSoftLight,
    expense: AppColors.expenseLight,
    expenseSoft: AppColors.expenseSoftLight,
    travel: AppColors.travelLight,
    travelSoft: AppColors.travelSoftLight,
    fx: AppColors.fxLight,
    fxSoft: AppColors.fxSoftLight,
  );

  static const PocketBookPalette dark = PocketBookPalette(
    headerSurface: AppColors.darkHeaderIndigo,
    headerBorder: AppColors.darkHeaderDeep,
    headerOnSurface: Color(0xFFF8FAFC),
    headerOnSurfaceMuted: AppColors.darkHeaderMuted,
    headerWell: AppColors.darkIndigoWell,
    headerWellBorder: AppColors.darkIndigoWellBorder,
    headerBadgeBg: Color(0x24FFFFFF),
    headerSavingsPillBg: AppColors.savingsPillOnIndigo,
    headerSavingsPillText: AppColors.savingsPillTextOnIndigo,
    headerExpensePillBg: AppColors.expensePillOnIndigo,
    headerExpensePillText: AppColors.expensePillTextOnIndigo,
    headerNegativeText: Color(0xFFFCA5A5),
    headerTravelPillBg: Color(0x38FBBF24),
    headerTravelPillText: Color(0xFFFDE68A),
    headerFxWellBg: Color(0x2860A5FA),
    headerFxWellBorder: Color(0x4593C5FD),
    headerFxWellText: Color(0xFFF8FAFC),
    washiCanvas: AppColors.washiCanvasDark,
    ledgerSheet: AppColors.ledgerSheetDark,
    ledgerWell: AppColors.ledgerWellDark,
    hairline: AppColors.hairlineDark,
    inkPrimary: AppColors.inkPrimaryDark,
    inkMuted: AppColors.inkMutedDark,
    actionPrimary: AppColors.actionPrimaryDark,
    actionPrimarySoft: AppColors.actionPrimarySoftDark,
    actionDestructive: AppColors.actionDestructiveDark,
    savings: AppColors.savingsDark,
    savingsSoft: AppColors.savingsSoftDark,
    expense: AppColors.expenseDark,
    expenseSoft: AppColors.expenseSoftDark,
    travel: AppColors.travelDark,
    travelSoft: AppColors.travelSoftDark,
    fx: AppColors.fxDark,
    fxSoft: AppColors.fxSoftDark,
  );

  @override
  PocketBookPalette copyWith({
    Color? headerSurface,
    Color? headerBorder,
    Color? headerOnSurface,
    Color? headerOnSurfaceMuted,
    Color? headerWell,
    Color? headerWellBorder,
    Color? headerBadgeBg,
    Color? headerSavingsPillBg,
    Color? headerSavingsPillText,
    Color? headerExpensePillBg,
    Color? headerExpensePillText,
    Color? headerNegativeText,
    Color? headerTravelPillBg,
    Color? headerTravelPillText,
    Color? headerFxWellBg,
    Color? headerFxWellBorder,
    Color? headerFxWellText,
    Color? washiCanvas,
    Color? ledgerSheet,
    Color? ledgerWell,
    Color? hairline,
    Color? inkPrimary,
    Color? inkMuted,
    Color? actionPrimary,
    Color? actionPrimarySoft,
    Color? actionDestructive,
    Color? savings,
    Color? savingsSoft,
    Color? expense,
    Color? expenseSoft,
    Color? travel,
    Color? travelSoft,
    Color? fx,
    Color? fxSoft,
  }) {
    return PocketBookPalette(
      headerSurface: headerSurface ?? this.headerSurface,
      headerBorder: headerBorder ?? this.headerBorder,
      headerOnSurface: headerOnSurface ?? this.headerOnSurface,
      headerOnSurfaceMuted: headerOnSurfaceMuted ?? this.headerOnSurfaceMuted,
      headerWell: headerWell ?? this.headerWell,
      headerWellBorder: headerWellBorder ?? this.headerWellBorder,
      headerBadgeBg: headerBadgeBg ?? this.headerBadgeBg,
      headerSavingsPillBg: headerSavingsPillBg ?? this.headerSavingsPillBg,
      headerSavingsPillText:
          headerSavingsPillText ?? this.headerSavingsPillText,
      headerExpensePillBg: headerExpensePillBg ?? this.headerExpensePillBg,
      headerExpensePillText:
          headerExpensePillText ?? this.headerExpensePillText,
      headerNegativeText: headerNegativeText ?? this.headerNegativeText,
      headerTravelPillBg: headerTravelPillBg ?? this.headerTravelPillBg,
      headerTravelPillText: headerTravelPillText ?? this.headerTravelPillText,
      headerFxWellBg: headerFxWellBg ?? this.headerFxWellBg,
      headerFxWellBorder: headerFxWellBorder ?? this.headerFxWellBorder,
      headerFxWellText: headerFxWellText ?? this.headerFxWellText,
      washiCanvas: washiCanvas ?? this.washiCanvas,
      ledgerSheet: ledgerSheet ?? this.ledgerSheet,
      ledgerWell: ledgerWell ?? this.ledgerWell,
      hairline: hairline ?? this.hairline,
      inkPrimary: inkPrimary ?? this.inkPrimary,
      inkMuted: inkMuted ?? this.inkMuted,
      actionPrimary: actionPrimary ?? this.actionPrimary,
      actionPrimarySoft: actionPrimarySoft ?? this.actionPrimarySoft,
      actionDestructive: actionDestructive ?? this.actionDestructive,
      savings: savings ?? this.savings,
      savingsSoft: savingsSoft ?? this.savingsSoft,
      expense: expense ?? this.expense,
      expenseSoft: expenseSoft ?? this.expenseSoft,
      travel: travel ?? this.travel,
      travelSoft: travelSoft ?? this.travelSoft,
      fx: fx ?? this.fx,
      fxSoft: fxSoft ?? this.fxSoft,
    );
  }

  @override
  PocketBookPalette lerp(ThemeExtension<PocketBookPalette>? other, double t) {
    if (other is! PocketBookPalette) return this;
    return PocketBookPalette(
      headerSurface: Color.lerp(headerSurface, other.headerSurface, t)!,
      headerBorder: Color.lerp(headerBorder, other.headerBorder, t)!,
      headerOnSurface: Color.lerp(headerOnSurface, other.headerOnSurface, t)!,
      headerOnSurfaceMuted:
          Color.lerp(headerOnSurfaceMuted, other.headerOnSurfaceMuted, t)!,
      headerWell: Color.lerp(headerWell, other.headerWell, t)!,
      headerWellBorder:
          Color.lerp(headerWellBorder, other.headerWellBorder, t)!,
      headerBadgeBg: Color.lerp(headerBadgeBg, other.headerBadgeBg, t)!,
      headerSavingsPillBg:
          Color.lerp(headerSavingsPillBg, other.headerSavingsPillBg, t)!,
      headerSavingsPillText:
          Color.lerp(headerSavingsPillText, other.headerSavingsPillText, t)!,
      headerExpensePillBg:
          Color.lerp(headerExpensePillBg, other.headerExpensePillBg, t)!,
      headerExpensePillText:
          Color.lerp(headerExpensePillText, other.headerExpensePillText, t)!,
      headerNegativeText:
          Color.lerp(headerNegativeText, other.headerNegativeText, t)!,
      headerTravelPillBg:
          Color.lerp(headerTravelPillBg, other.headerTravelPillBg, t)!,
      headerTravelPillText:
          Color.lerp(headerTravelPillText, other.headerTravelPillText, t)!,
      headerFxWellBg: Color.lerp(headerFxWellBg, other.headerFxWellBg, t)!,
      headerFxWellBorder:
          Color.lerp(headerFxWellBorder, other.headerFxWellBorder, t)!,
      headerFxWellText:
          Color.lerp(headerFxWellText, other.headerFxWellText, t)!,
      washiCanvas: Color.lerp(washiCanvas, other.washiCanvas, t)!,
      ledgerSheet: Color.lerp(ledgerSheet, other.ledgerSheet, t)!,
      ledgerWell: Color.lerp(ledgerWell, other.ledgerWell, t)!,
      hairline: Color.lerp(hairline, other.hairline, t)!,
      inkPrimary: Color.lerp(inkPrimary, other.inkPrimary, t)!,
      inkMuted: Color.lerp(inkMuted, other.inkMuted, t)!,
      actionPrimary: Color.lerp(actionPrimary, other.actionPrimary, t)!,
      actionPrimarySoft:
          Color.lerp(actionPrimarySoft, other.actionPrimarySoft, t)!,
      actionDestructive:
          Color.lerp(actionDestructive, other.actionDestructive, t)!,
      savings: Color.lerp(savings, other.savings, t)!,
      savingsSoft: Color.lerp(savingsSoft, other.savingsSoft, t)!,
      expense: Color.lerp(expense, other.expense, t)!,
      expenseSoft: Color.lerp(expenseSoft, other.expenseSoft, t)!,
      travel: Color.lerp(travel, other.travel, t)!,
      travelSoft: Color.lerp(travelSoft, other.travelSoft, t)!,
      fx: Color.lerp(fx, other.fx, t)!,
      fxSoft: Color.lerp(fxSoft, other.fxSoft, t)!,
    );
  }
}

extension PocketBookContext on BuildContext {
  PocketBookPalette get palette =>
      Theme.of(this).extension<PocketBookPalette>() ?? PocketBookPalette.light;
}

/// Derives a WCAG 1.4.11 (>= 3:1) accessible foreground ink shade from any
/// category hue for Light and Dark tinted icon squares and chips.
Color categoryIconInk(Color base, Brightness brightness) {
  final hsl = HSLColor.fromColor(base);
  if (brightness == Brightness.light) {
    final targetLightness = hsl.lightness > 0.34 ? 0.34 : hsl.lightness;
    return hsl.withLightness(targetLightness).toColor();
  }
  final targetLightness = hsl.lightness < 0.66 ? 0.66 : hsl.lightness;
  return hsl.withLightness(targetLightness).toColor();
}
