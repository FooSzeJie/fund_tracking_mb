import 'package:material_ui/material_ui.dart';
import 'app_colors.dart';

/// Indigo Pocket Book adaptive Material 3 themes (Light & Dark).
/// Designed for Android & iOS mobile clarity: hairline-ruled ledger sheets,
/// >= 48dp touch targets, disciplined scale contrast, and zero decorative chrome.
abstract final class AppTheme {
  static const double radiusSm = 8;
  static const double radiusMd = 12;
  static const double radiusLg = 14;
  static const double radiusSheet = 24;

  static ThemeData get light {
    const colorScheme = ColorScheme.light(
      primary: AppColors.sumiIndigo,
      onPrimary: Colors.white,
      primaryContainer: AppColors.sumiIndigoSoft,
      onPrimaryContainer: AppColors.sumiIndigo,
      secondary: AppColors.actionPrimaryLight,
      onSecondary: Colors.white,
      secondaryContainer: AppColors.sumiIndigoSoft,
      onSecondaryContainer: AppColors.sumiIndigo,
      tertiary: AppColors.travelLight,
      onTertiary: Colors.white,
      tertiaryContainer: AppColors.travelSoftLight,
      onTertiaryContainer: AppColors.travelLight,
      surface: AppColors.ledgerSheetLight,
      onSurface: AppColors.inkPrimaryLight,
      onSurfaceVariant: AppColors.inkMutedLight,
      surfaceContainerHighest: AppColors.ledgerWellLight,
      error: AppColors.expenseLight,
      onError: Colors.white,
      outline: AppColors.hairlineLight,
      outlineVariant: AppColors.hairlineLight,
    );

    return _buildTheme(
      colorScheme: colorScheme,
      palette: PocketBookPalette.light,
      isDark: false,
    );
  }

  static ThemeData get dark {
    const colorScheme = ColorScheme.dark(
      primary: Color(0xFF93B8E8),
      onPrimary: Color(0xFF0C1829),
      primaryContainer: AppColors.darkIndigoSoft,
      onPrimaryContainer: Color(0xFFE3EAF4),
      secondary: AppColors.actionPrimaryDark,
      onSecondary: Colors.white,
      secondaryContainer: AppColors.darkIndigoSoft,
      onSecondaryContainer: Color(0xFFE3EAF4),
      tertiary: AppColors.travelDark,
      onTertiary: Color(0xFF1C1304),
      tertiaryContainer: AppColors.travelSoftDark,
      onTertiaryContainer: Color(0xFFFDE68A),
      surface: AppColors.ledgerSheetDark,
      onSurface: AppColors.inkPrimaryDark,
      onSurfaceVariant: AppColors.inkMutedDark,
      surfaceContainerHighest: AppColors.ledgerWellDark,
      error: AppColors.expenseDark,
      onError: Color(0xFF2B0A0A),
      outline: AppColors.hairlineDark,
      outlineVariant: AppColors.hairlineDark,
    );

    return _buildTheme(
      colorScheme: colorScheme,
      palette: PocketBookPalette.dark,
      isDark: true,
    );
  }

  static ThemeData _buildTheme({
    required ColorScheme colorScheme,
    required PocketBookPalette palette,
    required bool isDark,
  }) {
    final base = ThemeData(
      useMaterial3: true,
      brightness: isDark ? Brightness.dark : Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: palette.washiCanvas,
      extensions: [palette],
    );

    final textTheme = base.textTheme.copyWith(
      headlineLarge: base.textTheme.headlineLarge?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.7,
        height: 1.12,
        color: palette.inkPrimary,
      ),
      headlineMedium: base.textTheme.headlineMedium?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.5,
        height: 1.15,
        color: palette.inkPrimary,
      ),
      titleLarge: base.textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        color: palette.inkPrimary,
      ),
      titleMedium: base.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.15,
        color: palette.inkPrimary,
      ),
      titleSmall: base.textTheme.titleSmall?.copyWith(
        fontWeight: FontWeight.w600,
        color: palette.inkPrimary,
      ),
      bodyMedium: base.textTheme.bodyMedium?.copyWith(
        height: 1.4,
        color: palette.inkPrimary,
      ),
      bodySmall: base.textTheme.bodySmall?.copyWith(
        height: 1.35,
        color: palette.inkMuted,
      ),
      labelLarge: base.textTheme.labelLarge?.copyWith(
        fontWeight: FontWeight.w600,
      ),
      labelMedium: base.textTheme.labelMedium?.copyWith(
        fontWeight: FontWeight.w600,
        color: palette.inkMuted,
      ),
    );

    return base.copyWith(
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: palette.washiCanvas,
        foregroundColor: palette.inkPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: palette.ledgerSheet,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusLg),
          side: BorderSide(color: palette.hairline, width: 1),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: palette.hairline,
        thickness: 1,
        space: 1,
      ),
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        minVerticalPadding: 8,
        iconColor: palette.inkPrimary,
        textColor: palette.inkPrimary,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? palette.ledgerWell : palette.ledgerSheet,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: BorderSide(
            color: isDark
                ? AppColors.controlBorderDark
                : AppColors.controlBorderLight,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: BorderSide(
            color: isDark
                ? AppColors.controlBorderDark
                : AppColors.controlBorderLight,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: BorderSide(color: palette.expense),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: BorderSide(color: palette.expense, width: 1.8),
        ),
        labelStyle: TextStyle(color: palette.inkMuted),
        hintStyle: TextStyle(color: palette.inkMuted),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: palette.actionPrimary,
          foregroundColor: Colors.white,
          minimumSize: const Size(48, 48),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMd),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 15,
            letterSpacing: -0.1,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colorScheme.primary,
          minimumSize: const Size(48, 48),
          side: BorderSide(
            color: isDark
                ? AppColors.controlBorderDark
                : AppColors.controlBorderLight,
            width: 1.1,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMd),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colorScheme.primary,
          minimumSize: const Size(48, 48),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: palette.actionPrimary,
        foregroundColor: Colors.white,
        elevation: 3,
        highlightElevation: 5,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(48, 48)),
          side: WidgetStatePropertyAll(
            BorderSide(
              color: isDark
                  ? AppColors.controlBorderDark
                  : AppColors.controlBorderLight,
            ),
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(radiusMd),
            ),
          ),
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return colorScheme.primaryContainer;
            }
            return palette.ledgerSheet;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return colorScheme.onPrimaryContainer;
            }
            return palette.inkMuted;
          }),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: palette.ledgerSheet,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: 76,
        indicatorColor: colorScheme.primaryContainer,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 22,
            color: isSelected
                ? colorScheme.onPrimaryContainer
                : palette.inkMuted,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return textTheme.labelSmall?.copyWith(
            fontSize: 11.5,
            color: isSelected
                ? colorScheme.onPrimaryContainer
                : palette.inkMuted,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: palette.ledgerSheet,
        indicatorColor: colorScheme.primaryContainer,
        selectedIconTheme: IconThemeData(color: colorScheme.onPrimaryContainer),
        unselectedIconTheme: IconThemeData(color: palette.inkMuted),
        selectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          color: colorScheme.onPrimaryContainer,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          color: palette.inkMuted,
          fontWeight: FontWeight.w500,
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: palette.ledgerSheet,
        selectedColor: colorScheme.primaryContainer,
        checkmarkColor: colorScheme.onPrimaryContainer,
        labelStyle: textTheme.labelMedium?.copyWith(
          color: palette.inkPrimary,
          fontWeight: FontWeight.w600,
        ),
        secondaryLabelStyle: textTheme.labelMedium?.copyWith(
          color: colorScheme.onPrimaryContainer,
          fontWeight: FontWeight.w700,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        side: BorderSide(
          color: isDark
              ? AppColors.controlBorderDark
              : AppColors.controlBorderLight,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: palette.ledgerSheet,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(radiusSheet)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark ? const Color(0xFF1F2F46) : AppColors.sumiIndigo,
        contentTextStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusMd),
        ),
      ),
    );
  }
}
