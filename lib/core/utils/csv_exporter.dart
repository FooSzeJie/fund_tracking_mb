import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/finance_ui_provider.dart';

/// Pure-Dart RFC-4180 CSV generator for Daily Activity and Travel Group exports.
abstract final class CsvExporter {
  static String escape(String value) {
    final cleaned = value.replaceAll('\r\n', ' ').replaceAll('\n', ' ');
    if (cleaned.contains(',') || cleaned.contains('"')) {
      return '"${cleaned.replaceAll('"', '""')}"';
    }
    return cleaned;
  }

  static String _fmtDate(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }

  static String buildDailyActivityCsv({
    required List<ExpenseItem> expenses,
    required List<IncomeItem> incomes,
    required FinanceUiState state,
  }) {
    final buf = StringBuffer()
      ..writeln(
        'Date,Type,Title,Category/Source,Payment Method,Amount,Currency,Exchange Rate,Home Amount (${state.baseCurrency}),Note',
      );

    final rows = <(DateTime, String)>[];
    for (final e in expenses) {
      final cat = state.categoryById(e.categoryId)?.name ?? '';
      final pm = state.paymentMethodById(e.paymentMethodId)?.name ?? '';
      final line = [
        _fmtDate(e.date),
        'Expense',
        escape(e.title.isNotEmpty ? e.title : cat),
        escape(cat),
        escape(pm),
        (-e.amount).toStringAsFixed(2),
        e.currency,
        e.exchangeRate.toStringAsFixed(4),
        (-e.baseAmount).toStringAsFixed(2),
        escape(e.note),
      ].join(',');
      rows.add((e.date, line));
    }

    for (final inc in incomes) {
      final line = [
        _fmtDate(inc.date),
        'Income',
        escape(inc.title),
        escape(inc.source),
        '',
        inc.amount.toStringAsFixed(2),
        inc.currency,
        inc.exchangeRate.toStringAsFixed(4),
        inc.baseAmount.toStringAsFixed(2),
        escape(inc.note),
      ].join(',');
      rows.add((inc.date, line));
    }

    rows.sort((a, b) => b.$1.compareTo(a.$1));
    for (final row in rows) {
      buf.writeln(row.$2);
    }
    return buf.toString();
  }

  static String buildGroupExpensesCsv({
    required TravelGroup group,
    required List<ExpenseItem> expenses,
    required FinanceUiState state,
  }) {
    final homeCurrency = state.effectiveHomeCurrencyForGroup(group);
    final buf = StringBuffer()
      ..writeln(
        'Date,Title,Category,Payment Method,Split Type,Paid By,Amount,Currency,Group Amount (${group.currency}),Home Amount ($homeCurrency),Note',
      );

    final sorted = List<ExpenseItem>.from(expenses)
      ..sort((a, b) => b.date.compareTo(a.date));
    for (final e in sorted) {
      final cat = state.categoryById(e.categoryId)?.name ?? '';
      final pm = state.paymentMethodById(e.paymentMethodId)?.name ?? '';
      final grpAmt = e.groupAmount ??
          (e.amount * state.rateBetween(e.currency, group.currency));
      final homeAmt = state.expenseAmountInGroupHomeCurrency(e, group);
      final splitLabel = group.mode == GroupMode.shared
          ? (e.splitMode == ExpenseSplitMode.self ? 'Self Pay' : 'Share Pay')
          : 'Personal';
      buf.writeln(
        [
          _fmtDate(e.date),
          escape(e.title.isNotEmpty ? e.title : cat),
          escape(cat),
          escape(pm),
          splitLabel,
          escape(e.paidByDisplayName),
          e.amount.toStringAsFixed(2),
          e.currency,
          grpAmt.toStringAsFixed(2),
          homeAmt.toStringAsFixed(2),
          escape(e.note),
        ].join(','),
      );
    }
    return buf.toString();
  }
}

/// Platform bridge to export & open the system share sheet for a CSV file.
abstract class CsvShareService {
  Future<bool> shareCsv({
    required String fileName,
    required String content,
    required String subject,
  });
}

class MethodChannelCsvShareService implements CsvShareService {
  const MethodChannelCsvShareService();

  static const MethodChannel _channel =
      MethodChannel('personal_finance_tracking/app_updater');

  @override
  Future<bool> shareCsv({
    required String fileName,
    required String content,
    required String subject,
  }) async {
    try {
      final path = await _channel.invokeMethod<String>(
        'shareCsvFile',
        <String, dynamic>{
          'fileName': fileName,
          'content': content,
          'subject': subject,
        },
      );
      return path != null && path.isNotEmpty;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }
}

final csvShareServiceProvider = Provider<CsvShareService>((ref) {
  return const MethodChannelCsvShareService();
});
