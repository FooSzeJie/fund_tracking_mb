import 'package:material_ui/material_ui.dart';
import '../../l10n/app_localizations.dart';
import '../state/finance_ui_provider.dart';

/// Convenient localization helpers for widgets, system categories, and payment methods.
extension L10nContext on BuildContext {
  /// Returns the active [AppLocalizations] instance from the widget tree.
  AppLocalizations get l10n => AppLocalizations.of(this)!;

  /// Returns the active BCP-47 locale tag (e.g., `en` or `zh`) for `intl` formatters.
  String get localeTag => Localizations.localeOf(this).toLanguageTag();
}

/// Maps built-in system category IDs to localized labels while preserving
/// user-created custom category names verbatim.
String localizedCategoryName(
  CategoryItem? category,
  AppLocalizations l10n, {
  String? fallback,
}) {
  if (category == null) return fallback ?? l10n.catOther;
  return switch (category.id) {
    'cat_fnb' => l10n.catFoodBeverage,
    'cat_item' => l10n.catItem,
    'cat_game' => l10n.catGame,
    'cat_network' => l10n.catNetworkFee,
    'cat_transport' => l10n.catTransport,
    'cat_bills' => l10n.catBills,
    'cat_other' => l10n.catOther,
    _ => category.name,
  };
}

/// Maps built-in system payment method IDs to localized labels while preserving
/// user-created custom payment method names verbatim.
String localizedPaymentMethodName(
  PaymentMethodItem? method,
  AppLocalizations l10n, {
  String? fallback,
}) {
  if (method == null) return fallback ?? l10n.pmOther;
  return switch (method.id) {
    'pm_cash' => l10n.pmCash,
    'pm_tng' => l10n.pmTng,
    'pm_debit' => l10n.pmDebitCard,
    'pm_credit' => l10n.pmCreditCard,
    'pm_other' => l10n.pmOther,
    _ => method.name,
  };
}
