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
  };

  static const List<String> supportedCurrencies = [
    'MYR',
    'USD',
    'SGD',
    'JPY',
    'EUR',
    'GBP',
    'THB',
  ];

  /// Approximate sample FX rates to MYR for offline UI preview.
  /// Real transactions lock rates from the backend API.
  static const Map<String, double> _rateToMyr = {
    'MYR': 1.0,
    'USD': 4.45,
    'SGD': 3.30,
    'JPY': 0.0295,
    'EUR': 4.82,
    'GBP': 5.65,
    'THB': 0.13,
  };

  static double estimateRate(String fromCurrency, String toCurrency) {
    if (fromCurrency == toCurrency) return 1.0;
    final fromToMyr = _rateToMyr[fromCurrency] ?? 1.0;
    final toToMyr = _rateToMyr[toCurrency] ?? 1.0;
    return fromToMyr / toToMyr;
  }

  static String format(
    double amount,
    String currency, {
    bool showSign = false,
  }) {
    final symbol = _symbols[currency] ?? '$currency ';
    final decimals = currency == 'JPY' ? 0 : 2;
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
