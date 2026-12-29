import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/l10n_extensions.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/state/finance_ui_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_alert.dart';
import '../../../../core/widgets/searchable_currency_picker.dart';

/// Opens the Add / Edit Extra Income bottom sheet (for part-time, freelance,
/// bonus, or any irregular income added on top of Base Monthly Revenue).
Future<void> showIncomeEditorSheet(
  BuildContext context, {
  IncomeItem? existingIncome,
  DateTime? initialDate,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => IncomeEditorSheet(
      existingIncome: existingIncome,
      initialDate: initialDate,
    ),
  );
}

class IncomeEditorSheet extends ConsumerStatefulWidget {
  const IncomeEditorSheet({
    super.key,
    this.existingIncome,
    this.initialDate,
  });

  final IncomeItem? existingIncome;
  final DateTime? initialDate;

  @override
  ConsumerState<IncomeEditorSheet> createState() => _IncomeEditorSheetState();
}

class _IncomeEditorSheetState extends ConsumerState<IncomeEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _sourceController = TextEditingController();
  final _amountController = TextEditingController();
  final _rateController = TextEditingController(text: '1.0000');
  final _noteController = TextEditingController();

  late String _currency;
  late DateTime _date;
  bool _submitting = false;

  bool get _isEditing => widget.existingIncome != null;

  @override
  void initState() {
    super.initState();
    final state = ref.read(financeUiProvider);
    final existing = widget.existingIncome;
    if (existing != null) {
      _titleController.text = existing.title;
      _sourceController.text = existing.source;
      _currency = existing.currency;
      _amountController.text = CurrencyFormatter.isZeroDecimal(existing.currency)
          ? existing.amount.toStringAsFixed(0)
          : existing.amount.toStringAsFixed(2);
      _rateController.text = existing.exchangeRate.toStringAsFixed(4);
      _date = existing.date;
      _noteController.text = existing.note;
    } else {
      _currency = state.baseCurrency;
      _date = widget.initialDate ?? DateTime.now();
      _syncRateField(state.baseCurrency);
    }
  }

  void _syncRateField(String baseCurrency) {
    final rate = ref.read(financeUiProvider).rateBetween(_currency, baseCurrency);
    _rateController.text = rate.toStringAsFixed(4);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _sourceController.dispose();
    _amountController.dispose();
    _rateController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null && mounted) {
      setState(() => _date = picked);
    }
  }

  Future<void> _submit() async {
    if (_submitting || !_formKey.currentState!.validate()) return;
    final state = ref.read(financeUiProvider);
    final notifier = ref.read(financeUiProvider.notifier);
    final l10n = context.l10n;

    final amount = double.parse(_amountController.text.trim());
    final rate = _currency == state.baseCurrency
        ? 1.0
        : (double.tryParse(_rateController.text.trim()) ?? 1.0);

    setState(() => _submitting = true);
    try {
      if (_isEditing) {
        await notifier.updateIncome(
          id: widget.existingIncome!.id,
          title: _titleController.text,
          source: _sourceController.text,
          amount: amount,
          currency: _currency,
          exchangeRate: rate,
          date: _date,
          note: _noteController.text,
        );
        if (!mounted) return;
        AppAlert.success(context, l10n.snackIncomeUpdated);
      } else {
        await notifier.addIncome(
          title: _titleController.text,
          source: _sourceController.text,
          amount: amount,
          currency: _currency,
          exchangeRate: rate,
          date: _date,
          note: _noteController.text,
        );
        if (!mounted) return;
        AppAlert.success(context, l10n.snackIncomeSaved);
      }
      Navigator.of(context).pop();
    } on ApiException catch (e) {
      if (!mounted) return;
      AppAlert.error(context, e.message);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _confirmDelete() async {
    final existing = widget.existingIncome;
    if (existing == null || _submitting) return;
    final l10n = context.l10n;
    final palette = context.palette;

    final confirmed = await showDialog<bool>(
      context: context,
      useRootNavigator: true,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.deleteIncomeConfirmTitle),
        content: Text(l10n.deleteIncomeConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: palette.actionDestructive,
              foregroundColor: Colors.white,
            ),
            child: Text(l10n.commonDelete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _submitting = true);
    try {
      await ref.read(financeUiProvider.notifier).deleteIncome(existing.id);
      if (!mounted) return;
      AppAlert.success(context, l10n.snackIncomeDeleted);
      Navigator.of(context).pop();
    } on ApiException catch (e) {
      if (!mounted) return;
      AppAlert.error(context, e.message);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(financeUiProvider);
    final theme = Theme.of(context);
    final palette = context.palette;
    final l10n = context.l10n;
    final localeTag = context.localeTag;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    final parsedAmount = double.tryParse(_amountController.text.trim()) ?? 0;
    final parsedRate = double.tryParse(_rateController.text.trim()) ?? 1.0;
    final showFxRow = _currency != state.baseCurrency;

    final presets = [
      l10n.incomePresetPartTime,
      l10n.incomePresetFreelance,
      l10n.incomePresetBonus,
      l10n.incomePresetAllowance,
      l10n.incomePresetInvestment,
      l10n.incomePresetOther,
    ];

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 12, 20, bottomInset + 22),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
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
                    child: Text(
                      _isEditing ? l10n.incomeEditTitle : l10n.incomeAddTitle,
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  if (_isEditing)
                    IconButton(
                      key: const ValueKey('income_editor_delete_btn'),
                      onPressed: _confirmDelete,
                      icon: Icon(
                        Icons.delete_outline_rounded,
                        color: palette.expense,
                      ),
                      tooltip: l10n.commonDelete,
                    ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                    tooltip: l10n.commonClose,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final preset in presets)
                    ChoiceChip(
                      showCheckmark: false,
                      label: Text(preset),
                      selected: _sourceController.text.trim() == preset,
                      onSelected: (_) {
                        setState(() {
                          _sourceController.text = preset;
                          if (_titleController.text.trim().isEmpty) {
                            _titleController.text = preset;
                          }
                        });
                      },
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 3,
                    child: TextFormField(
                      key: const ValueKey('income_amount_field'),
                      controller: _amountController,
                      onChanged: (_) => setState(() {}),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                      decoration: InputDecoration(
                        labelText: l10n.revenueAmountLabel(_currency),
                      ),
                      validator: (v) {
                        final parsed = double.tryParse((v ?? '').trim());
                        if (parsed == null || parsed <= 0) {
                          return l10n.validationAmountPositive;
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: SearchableCurrencyField(
                      label: l10n.commonCurrency,
                      value: _currency,
                      currencies: state.availableCurrencies,
                      onChanged: (v) {
                        setState(() {
                          _currency = v;
                          _syncRateField(state.baseCurrency);
                        });
                      },
                    ),
                  ),
                ],
              ),
              if (showFxRow) ...[
                const SizedBox(height: 12),
                TextFormField(
                  controller: _rateController,
                  onChanged: (_) => setState(() {}),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: l10n.quickAddExchangeRateTo(
                      _currency,
                      state.baseCurrency,
                    ),
                  ),
                  validator: (v) {
                    final parsed = double.tryParse((v ?? '').trim());
                    if (parsed == null || parsed <= 0) {
                      return l10n.validationFxRatePositive;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: palette.savingsSoft,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.quickAddFxPreview,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: palette.savings,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        CurrencyFormatter.format(
                          parsedAmount * parsedRate,
                          state.baseCurrency,
                        ),
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: palette.savings,
                          fontWeight: FontWeight.w800,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 12),
              TextFormField(
                key: const ValueKey('income_title_field'),
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: l10n.incomeTitleLabel,
                  hintText: l10n.incomeTitleHint,
                ),
                validator: (v) =>
                    (v ?? '').trim().isEmpty ? l10n.incomeTitleLabel : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const ValueKey('income_source_field'),
                controller: _sourceController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: l10n.incomeSourceLabel,
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.calendar_today_outlined, size: 17),
                label: Text(
                  l10n.quickAddDateLabel(
                    CurrencyFormatter.formatShortDate(
                      _date,
                      locale: localeTag,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _noteController,
                decoration: InputDecoration(
                  labelText: l10n.fieldNoteLabel,
                  hintText: l10n.fieldNoteHint,
                ),
              ),
              const SizedBox(height: 18),
              FilledButton(
                key: const ValueKey('income_save_btn'),
                onPressed: _submitting ? null : _submit,
                child: _submitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(
                        _isEditing ? l10n.btnUpdateIncome : l10n.btnSaveIncome,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
