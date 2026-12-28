import 'package:intl/intl.dart';

/// ISO-4217 currency & date formatting helpers.
abstract final class CurrencyFormatter {
  static const Map<String, String> _symbols = {
    'MYR': 'RM ',
    'USD': '\$',
    'SGD': 'S\$',
    'JPY': '¥',
    'EUR': '€',
    'GBP': '£',
    'THB': '฿',
    'AUD': 'A\$',
    'CNY': 'CN¥',
    'HKD': 'HK\$',
    'IDR': 'Rp ',
    'KRW': '₩',
    'TWD': 'NT\$',
    'VND': '₫',
    'PHP': '₱',
    'CAD': 'C\$',
    'NZD': 'NZ\$',
    'CHF': 'CHF ',
    'INR': '₹',
  };

  static const Map<String, String> _names = {
    'MYR': 'Malaysian Ringgit',
    'USD': 'US Dollar',
    'SGD': 'Singapore Dollar',
    'JPY': 'Japanese Yen',
    'EUR': 'Euro',
    'GBP': 'British Pound',
    'THB': 'Thai Baht',
    'AUD': 'Australian Dollar',
    'CNY': 'Chinese Yuan',
    'HKD': 'Hong Kong Dollar',
    'IDR': 'Indonesian Rupiah',
    'KRW': 'South Korean Won',
    'TWD': 'New Taiwan Dollar',
    'VND': 'Vietnamese Dong',
    'PHP': 'Philippine Peso',
    'CAD': 'Canadian Dollar',
    'NZD': 'New Zealand Dollar',
    'CHF': 'Swiss Franc',
    'INR': 'Indian Rupee',
  };

  static String symbolFor(String currency) {
    final code = currency.trim().toUpperCase();
    return (_symbols[code] ?? code).trim();
  }

  static String nameFor(String currency) {
    final code = currency.trim().toUpperCase();
    return _names[code] ?? code;
  }

  static const Set<String> _zeroDecimalCurrencies = {
    'JPY',
    'KRW',
    'VND',
    'IDR',
  };

  static bool isZeroDecimal(String currency) =>
      _zeroDecimalCurrencies.contains(currency.trim().toUpperCase());

  static const List<String> supportedCurrencies = [
    'MYR',
    'USD',
    'SGD',
    'JPY',
    'EUR',
    'GBP',
    'THB',
  ];

  /// Builds a deduplicated dropdown currency list combining live backend currencies
  /// (including any custom currencies added in the Superadmin Dashboard) with core defaults.
  static List<String> mergeCurrencies(
    Iterable<String> dynamicCodes, {
    Iterable<String> ensureIncluded = const [],
  }) {
    final normalizedDynamic = <String>{
      for (final raw in dynamicCodes)
        if (raw.trim().length == 3) raw.trim().toUpperCase(),
      for (final raw in ensureIncluded)
        if (raw.trim().length == 3) raw.trim().toUpperCase(),
    };

    if (normalizedDynamic.isEmpty) {
      return supportedCurrencies;
    }

    final ordered = <String>[];
    // Preserve core currency ordering when present, plus MYR always first if present
    for (final code in supportedCurrencies) {
      if (normalizedDynamic.contains(code)) {
        ordered.add(code);
      }
    }
    // Append newly added backend currencies alphabetically (e.g. AUD, CNY, KRW, TWD)
    final extras = normalizedDynamic
        .where((code) => !ordered.contains(code))
        .toList()
      ..sort();
    ordered.addAll(extras);
    return ordered;
  }

  static String format(
    double amount,
    String currency, {
    bool showSign = false,
  }) {
    final code = currency.trim().toUpperCase();
    final symbol = _symbols[code] ?? '$code ';
    final decimals = _zeroDecimalCurrencies.contains(code) ? 0 : 2;
    final formatter = NumberFormat.currency(
      symbol: symbol,
      decimalDigits: decimals,
    );
    final absFormatted = formatter.format(amount.abs());
    if (amount < 0) return '-$absFormatted';
    if (showSign && amount > 0) return '+$absFormatted';
    return absFormatted;
  }

  static String formatMonth(DateTime date, {String? locale}) =>
      DateFormat.yMMMM(locale).format(date);

  static String formatShortDate(DateTime date, {String? locale}) =>
      DateFormat.yMMMd(locale).format(date);

  static String formatDateRange(
    DateTime start,
    DateTime end, {
    String? locale,
  }) {
    final s = DateTime(start.year, start.month, start.day);
    final e = DateTime(end.year, end.month, end.day);
    if (s == e) return formatShortDate(s, locale: locale);
    if (s.year == e.year) {
      final fmt = DateFormat.MMMd(locale);
      return '${fmt.format(s)} – ${fmt.format(e)}';
    }
    final fmt = DateFormat.yMMMd(locale);
    return '${fmt.format(s)} – ${fmt.format(e)}';
  }

  static String formatDayHeader(
    DateTime date, {
    String? locale,
    String todayLabel = 'Today',
    String yesterdayLabel = 'Yesterday',
  }) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);
    if (target == today) {
      return '$todayLabel · ${DateFormat.MMMd(locale).format(date)}';
    }
    if (target == today.subtract(const Duration(days: 1))) {
      return '$yesterdayLabel · ${DateFormat.MMMd(locale).format(date)}';
    }
    return DateFormat.yMMMEd(locale).format(date);
  }
}
