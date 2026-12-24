import 'package:material_ui/material_ui.dart';

/// Semantic color tokens aligned with the web dashboard's neutral palette
/// and clear financial status indicators.
abstract final class AppColors {
  // Light surfaces & neutrals
  static const Color lightBackground = Color(0xFFF8F9FA);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceMuted = Color(0xFFF4F4F5);
  static const Color lightBorder = Color(0xFFE4E4E7);
  static const Color lightPrimary = Color(0xFF18181B);
  static const Color lightOnPrimary = Color(0xFFFAFAFA);
  static const Color lightTextPrimary = Color(0xFF09090B);
  static const Color lightTextMuted = Color(0xFF71717A);

  // Dark surfaces & neutrals
  static const Color darkBackground = Color(0xFF0F1115);
  static const Color darkSurface = Color(0xFF181A20);
  static const Color darkSurfaceMuted = Color(0xFF23262F);
  static const Color darkBorder = Color(0xFF2C303A);
  static const Color darkPrimary = Color(0xFFF4F4F5);
  static const Color darkOnPrimary = Color(0xFF18181B);
  static const Color darkTextPrimary = Color(0xFFFAFAFA);
  static const Color darkTextMuted = Color(0xFFA1A1AA);

  // Financial semantics
  static const Color income = Color(0xFF16A34A);
  static const Color incomeSoftLight = Color(0xFFDCFCE7);
  static const Color incomeSoftDark = Color(0xFF14532D);

  static const Color expense = Color(0xFFDC2626);
  static const Color expenseSoftLight = Color(0xFFFEE2E2);
  static const Color expenseSoftDark = Color(0xFF7F1D1D);

  static const Color transfer = Color(0xFF2563EB);
  static const Color transferSoftLight = Color(0xFFDBEAFE);
  static const Color transferSoftDark = Color(0xFF1E3A8A);

  static const Color warning = Color(0xFFD97706);
  static const Color warningSoftLight = Color(0xFFFEF3C7);
  static const Color warningSoftDark = Color(0xFF78350F);
}
