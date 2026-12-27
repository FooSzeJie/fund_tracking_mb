import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/l10n_extensions.dart';
import '../../../../core/network/finance_api_service.dart';
import '../../../../core/state/finance_ui_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';

/// Quick Travel Currency Converter modal sheet used inside Travel Groups and Group Detail.
Future<void> showCurrencyConverterSheet(
  BuildContext context, {
  required String initialFrom,
  required String initialTo,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => _CurrencyConverterSheet(
      initialFrom: initialFrom,
      initialTo: initialTo,
    ),
  );
}

class _CurrencyConverterSheet extends ConsumerStatefulWidget {
  const _CurrencyConverterSheet({
    required this.initialFrom,
    required this.initialTo,
  });

  final String initialFrom;
  final String initialTo;

  @override
  ConsumerState<_CurrencyConverterSheet> createState() =>
      _CurrencyConverterSheetState();
}

class _CurrencyConverterSheetState
    extends ConsumerState<_CurrencyConverterSheet> {
  final _amountController = TextEditingController(text: '100');
  final _rateController = TextEditingController();

  late String _from;
  late String _to;
  int _rateRequestId = 0;

  @override
  void initState() {
    super.initState();
    _from = widget.initialFrom;
    _to = widget.initialTo == widget.initialFrom
        ? (widget.initialFrom == 'MYR' ? 'SGD' : 'MYR')
        : widget.initialTo;
    unawaited(ref.read(financeUiProvider.notifier).refreshExchangeRates());
    _syncRate();
  }

  void _syncRate() {
    final cached = ref.read(financeUiProvider).rateBetween(_from, _to);
    _rateController.text = cached.toStringAsFixed(4);
    unawaited(_fetchLiveRate());
  }

  Future<void> _fetchLiveRate() async {
    final reqId = ++_rateRequestId;
    try {
      final res = await ref.read(financeApiClientProvider).convertCurrency(
            from: _from,
            to: _to,
            amount: 1.0,
          );
      if (!mounted || reqId != _rateRequestId) return;
      setState(() {
        _rateController.text = res.rate.toStringAsFixed(4);
      });
    } catch (_) {
      // Keep cached rate from state if offline.
    }
  }

  void _swap() {
    setState(() {
      final tmp = _from;
      _from = _to;
      _to = tmp;
      _syncRate();
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    _rateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.palette;
    final l10n = context.l10n;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    final amount = double.tryParse(_amountController.text.trim()) ?? 0;
    final rate = double.tryParse(_rateController.text.trim()) ?? 1.0;
    final converted = amount * rate;
    final availableCurrencies = CurrencyFormatter.mergeCurrencies(
      ref.watch(financeUiProvider).availableCurrencies,
      ensureIncluded: [_from, _to],
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 12, 20, bottomInset + 24),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 38,
                height: 4,
                margin: const EdgeInsets.only(bottom: 14),
                decoration: BoxDecoration(
                  color: palette.hairline,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.converterTitle,
                        style: theme.textTheme.titleLarge,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.converterSubtitle,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                  tooltip: l10n.commonClose,
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Currency From / Swap / To row
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: _from,
                    decoration: InputDecoration(labelText: l10n.converterFrom),
                    items: availableCurrencies
                        .map(
                          (c) => DropdownMenuItem(
                            value: c,
                            child: Text(
                              c,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v == null) return;
                      setState(() {
                        _from = v;
                        _syncRate();
                      });
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: IconButton.filledTonal(
                    onPressed: _swap,
                    tooltip: l10n.converterSwapTooltip,
                    icon: const Icon(Icons.swap_horiz_rounded),
                  ),
                ),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: _to,
                    decoration: InputDecoration(labelText: l10n.converterTo),
                    items: availableCurrencies
                        .map(
                          (c) => DropdownMenuItem(
                            value: c,
                            child: Text(
                              c,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v == null) return;
                      setState(() {
                        _to = v;
                        _syncRate();
                      });
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Amount and Rate inputs
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: TextFormField(
                    controller: _amountController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: '${l10n.commonAmount} ($_from)',
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 3,
                  child: TextFormField(
                    controller: _rateController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: l10n.converterRateLabel(_from, _to),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Converted Result Box (live region for screen readers)
            Semantics(
              container: true,
              liveRegion: true,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: palette.headerSurface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: palette.headerBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.converterResultLabel,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: palette.headerOnSurfaceMuted,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      CurrencyFormatter.format(converted, _to),
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: palette.headerOnSurface,
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${CurrencyFormatter.format(amount, _from)} · 1 $_from = ${rate.toStringAsFixed(4)} $_to',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: palette.headerOnSurfaceMuted,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
