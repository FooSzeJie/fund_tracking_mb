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

/// Maps built-in system categories to localized labels while preserving
/// user-created custom category names verbatim.
String localizedCategoryName(
  CategoryItem? category,
  AppLocalizations l10n, {
  String? fallback,
}) {
  if (category == null) return fallback ?? l10n.catOther;
  if (!category.isSystem) return category.name;
  return switch (category.name.trim().toLowerCase()) {
    'food & beverage' => l10n.catFoodBeverage,
    'item' => l10n.catItem,
    'game' => l10n.catGame,
    'network fee' => l10n.catNetworkFee,
    'transport' => l10n.catTransport,
    'bills' => l10n.catBills,
    'other' => l10n.catOther,
    _ => category.name,
  };
}

/// Maps built-in system payment methods to localized labels while preserving
/// user-created custom payment method names verbatim.
String localizedPaymentMethodName(
  PaymentMethodItem? method,
  AppLocalizations l10n, {
  String? fallback,
}) {
  if (method == null) return fallback ?? l10n.pmOther;
  if (!method.isSystem) return method.name;
  return switch (method.name.trim().toLowerCase()) {
    'cash' => l10n.pmCash,
    'tng' => l10n.pmTng,
    'debit card' => l10n.pmDebitCard,
    'credit card' => l10n.pmCreditCard,
    'other' => l10n.pmOther,
    _ => method.name,
  };
}

/// Legacy placeholder strings previously saved into `note` when left blank.
bool _isLegacyUntitledPlaceholder(String value) {
  final normalized = value.trim();
  return normalized == 'Untitled expense' || normalized == '未命名支出';
}

/// Resolves the user-facing display name for an expense, always localizing
/// unnamed items dynamically in the active app language instead of baking
/// a locale string into the database.
String localizedExpenseTitle(
  ExpenseItem expense,
  AppLocalizations l10n,
) {
  final title = expense.title.trim();
  if (title.isNotEmpty) return title;

  final note = expense.note.trim();
  if (note.isNotEmpty && !_isLegacyUntitledPlaceholder(note)) {
    return note;
  }

  return l10n.commonUntitledExpense;
}

/// Resolves the optional detail note of an expense, ignoring legacy baked-in
/// untitled placeholders.
String localizedExpenseNote(ExpenseItem expense) {
  final note = expense.note.trim();
  if (note.isEmpty || _isLegacyUntitledPlaceholder(note)) return '';
  return note;
}
