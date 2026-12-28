import 'package:material_ui/material_ui.dart';
import '../l10n/l10n_extensions.dart';
import '../theme/app_colors.dart';
import '../utils/currency_formatter.dart';
import 'searchable_option_picker.dart';

/// Opens a searchable currency picker modal sheet so users can quickly filter
/// by ISO code (e.g. `CNY`), symbol (`CN¥`), or currency name (`Chinese Yuan`).
Future<String?> showSearchableCurrencyPicker(
  BuildContext context, {
  required List<String> currencies,
  required String selectedCurrency,
  String? title,
}) async {
  final l10n = context.l10n;
  final palette = context.palette;

  final normalizedList = CurrencyFormatter.mergeCurrencies(
    currencies,
    ensureIncluded: [selectedCurrency],
  );

  final picked = await showSearchableOptionSheet<String>(
    context,
    title: title ?? l10n.pickerSelectCurrency,
    searchHint: l10n.pickerSearchCurrenciesHint,
    selectedValue: selectedCurrency.trim().toUpperCase(),
    options: normalizedList.map((code) {
      final symbol = CurrencyFormatter.symbolFor(code);
      final name = CurrencyFormatter.nameFor(code);
      final displayLabel = name == code ? code : '$code · $name';
      return SearchableOption<String>(
        value: code,
        label: displayLabel,
        searchTerms: '$code $symbol $name',
        icon: Icons.currency_exchange_rounded,
        iconColor: palette.fx,
        iconBackground: palette.fxSoft,
      );
    }).toList(),
  );
  return picked?.value;
}

/// Compact outlined currency selector styled like Material 3 form fields,
/// opening [showSearchableCurrencyPicker] on tap.
class SearchableCurrencyField extends StatelessWidget {
  const SearchableCurrencyField({
    super.key,
    required this.label,
    required this.value,
    required this.currencies,
    required this.onChanged,
    this.pickerTitle,
  });

  final String label;
  final String value;
  final List<String> currencies;
  final ValueChanged<String> onChanged;
  final String? pickerTitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.palette;

    return Semantics(
      button: true,
      label: '$label: $value',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () async {
            final selected = await showSearchableCurrencyPicker(
              context,
              currencies: currencies,
              selectedCurrency: value,
              title: pickerTitle,
            );
            if (selected != null && selected != value) {
              onChanged(selected);
            }
          },
          borderRadius: BorderRadius.circular(12),
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: label,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 14,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 20,
                  color: palette.inkMuted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
