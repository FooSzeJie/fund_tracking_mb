import 'package:material_ui/material_ui.dart';
import '../../l10n/app_localizations.dart';
import '../state/finance_ui_provider.dart';

/// Convenient localization helpers for widgets, enums, and built-in categories.
extension L10nContext on BuildContext {
  /// Returns the active [AppLocalizations] instance from the widget tree.
  AppLocalizations get l10n => AppLocalizations.of(this)!;

  /// Returns the active BCP-47 locale tag (e.g., `en` or `zh`) for `intl` formatters.
  String get localeTag => Localizations.localeOf(this).toLanguageTag();
}

/// Maps built-in system category IDs to localized labels while preserving
/// custom user-created category names verbatim.
String localizedCategoryName(
  CategoryItem? category,
  AppLocalizations l10n, {
  String? fallback,
}) {
  if (category == null) return fallback ?? l10n.commonGeneral;
  return switch (category.id) {
    'cat_food' => l10n.catFood,
    'cat_transport' => l10n.catTransport,
    'cat_shopping' => l10n.catShopping,
    'cat_bills' => l10n.catBills,
    'cat_travel' => l10n.catTravel,
    'cat_salary' => l10n.catSalary,
    'cat_freelance' => l10n.catFreelance,
    _ => category.name,
  };
}
