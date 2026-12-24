import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/l10n_extensions.dart';
import '../../../../core/state/finance_ui_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';

/// Opens the Quick Add Transaction modal bottom sheet.
/// Optionally pre-selects a [presetGroupId] when launched from a Travel/Group detail screen.
Future<void> showQuickAddTransactionSheet(
  BuildContext context, {
  String? presetGroupId,
  TransactionType initialType = TransactionType.expense,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => QuickAddTransactionSheet(
      presetGroupId: presetGroupId,
      initialType: initialType,
    ),
  );
}

class QuickAddTransactionSheet extends ConsumerStatefulWidget {
  const QuickAddTransactionSheet({
    super.key,
    this.presetGroupId,
    this.initialType = TransactionType.expense,
  });

  final String? presetGroupId;
  final TransactionType initialType;

  @override
  ConsumerState<QuickAddTransactionSheet> createState() =>
      _QuickAddTransactionSheetState();
}

class _QuickAddTransactionSheetState
    extends ConsumerState<QuickAddTransactionSheet> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _rateController = TextEditingController(text: '1.0000');
  final _noteController = TextEditingController();

  late TransactionType _type;
  late ExpenseScope _scope;
  late String _currency;
  late String _categoryId;
  String? _groupId;
  DateTime _date = DateTime.now();
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final state = ref.read(financeUiProvider);
    _type = widget.initialType;
    _scope =
        widget.presetGroupId != null ? ExpenseScope.group : ExpenseScope.daily;
    _groupId = widget.presetGroupId ??
        (state.groups.isNotEmpty ? state.groups.first.id : null);

    // Default currency to preset group's currency if provided, else user's base currency.
    final presetGroup =
        widget.presetGroupId != null ? state.groupById(widget.presetGroupId!) : null;
    _currency = presetGroup?.currency ?? state.baseCurrency;

    _categoryId = _defaultCategoryId(state, _type);
    _syncRateField(state.baseCurrency);
  }

  String _defaultCategoryId(FinanceUiState state, TransactionType type) {
    final isIncome = type == TransactionType.income;
    final match = state.categories.where((c) => c.isIncome == isIncome);
    return match.isNotEmpty ? match.first.id : state.categories.first.id;
  }

  void _syncRateField(String baseCurrency) {
    final rate = CurrencyFormatter.estimateRate(_currency, baseCurrency);
    _rateController.text = rate.toStringAsFixed(4);
  }

  @override
  void dispose() {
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
    if (picked != null) {
      setState(() => _date = picked);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _submitting) return;
    final l10n = context.l10n;

    if (_type == TransactionType.expense &&
        _scope == ExpenseScope.group &&
        _groupId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.snackSelectGroupFirst),
        ),
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      final amount = double.parse(_amountController.text.trim());
      final rate = double.tryParse(_rateController.text.trim()) ?? 1.0;

      ref.read(financeUiProvider.notifier).addTransaction(
            type: _type,
            scope: _scope,
            amount: amount,
            currency: _currency,
            exchangeRate: rate,
            categoryId: _categoryId,
            groupId: _scope == ExpenseScope.group ? _groupId : null,
            date: _date,
            note: _noteController.text.trim().isEmpty
                ? l10n.commonUntitledTransaction
                : _noteController.text,
          );

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.snackTransactionSaved)),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(financeUiProvider);
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final localeTag = context.localeTag;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    final filteredCategories = state.categories
        .where((c) => _type == TransactionType.income ? c.isIncome : !c.isIncome)
        .toList();

    final parsedAmount = double.tryParse(_amountController.text.trim()) ?? 0;
    final parsedRate = double.tryParse(_rateController.text.trim()) ?? 1.0;
    final showFxRow = _currency != state.baseCurrency;
    final convertedTargetCurrency = state.baseCurrency;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 12, 20, bottomInset + 20),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Drag handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.outline,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.quickAddTitle,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                    tooltip: l10n.commonClose,
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Transaction type selector: Expense / Income
              SegmentedButton<TransactionType>(
                segments: [
                  ButtonSegment(
                    value: TransactionType.expense,
                    label: Text(l10n.txTypeExpense),
                    icon: const Icon(Icons.arrow_upward_rounded, size: 16),
                  ),
                  ButtonSegment(
                    value: TransactionType.income,
                    label: Text(l10n.txTypeIncome),
                    icon: const Icon(Icons.arrow_downward_rounded, size: 16),
                  ),
                ],
                selected: {_type},
                onSelectionChanged: (selection) {
                  setState(() {
                    _type = selection.first;
                    _categoryId = _defaultCategoryId(state, _type);
                    _syncRateField(state.baseCurrency);
                  });
                },
              ),
              const SizedBox(height: 14),

              // Daily vs. Travel/Group mode toggle (for expenses)
              if (_type == TransactionType.expense) ...[
                SegmentedButton<ExpenseScope>(
                  segments: [
                    ButtonSegment(
                      value: ExpenseScope.daily,
                      label: Text(l10n.scopeDailyUse),
                      icon: const Icon(Icons.today_outlined, size: 16),
                    ),
                    ButtonSegment(
                      value: ExpenseScope.group,
                      label: Text(l10n.scopeTravelGroup),
                      icon: const Icon(Icons.luggage_outlined, size: 16),
                    ),
                  ],
                  selected: {_scope},
                  onSelectionChanged: (selection) {
                    setState(() {
                      _scope = selection.first;
                      if (_scope == ExpenseScope.group &&
                          _groupId != null) {
                        final grp = state.groupById(_groupId!);
                        if (grp != null) {
                          _currency = grp.currency;
                          _syncRateField(state.baseCurrency);
                        }
                      }
                    });
                  },
                ),
                const SizedBox(height: 14),
              ],

              // Group selector when in Travel/Group expense mode
              if (_type == TransactionType.expense &&
                  _scope == ExpenseScope.group) ...[
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: _groupId,
                  decoration: InputDecoration(
                    labelText: l10n.fieldTravelGroup,
                    prefixIcon: const Icon(Icons.group_work_outlined),
                  ),
                  items: state.groups
                      .map(
                        (g) => DropdownMenuItem(
                          value: g.id,
                          child: Text(
                            '${g.name} (${g.currency})',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      _groupId = value;
                      final grp = value != null ? state.groupById(value) : null;
                      if (grp != null) {
                        _currency = grp.currency;
                        _syncRateField(state.baseCurrency);
                      }
                    });
                  },
                ),
                const SizedBox(height: 14),
              ],

              // Amount & Currency row
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 3,
                    child: TextFormField(
                      controller: _amountController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        labelText: l10n.commonAmount,
                        hintText: '0.00',
                      ),
                      validator: (value) {
                        final parsed = double.tryParse((value ?? '').trim());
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
                    child: DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: _currency,
                      decoration: InputDecoration(
                        labelText: l10n.commonCurrency,
                      ),
                      items: CurrencyFormatter.supportedCurrencies
                          .map(
                            (code) => DropdownMenuItem(
                              value: code,
                              child: Text(code),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value == null) return;
                        setState(() {
                          _currency = value;
                          _syncRateField(state.baseCurrency);
                        });
                      },
                    ),
                  ),
                ],
              ),

              // Multi-currency conversion preview when currency differs from target
              if (showFxRow) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.currency_exchange_rounded,
                            size: 16,
                            color: AppColors.transfer,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              l10n.quickAddFxPreview,
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Text(
                            '≈ ${CurrencyFormatter.format(parsedAmount * parsedRate, convertedTargetCurrency)}',
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.transfer,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _rateController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          labelText: l10n.quickAddExchangeRateTo(
                            convertedTargetCurrency,
                          ),
                          isDense: true,
                        ),
                        validator: (value) {
                          final parsed = double.tryParse((value ?? '').trim());
                          if (parsed == null || parsed <= 0) {
                            return l10n.validationFxRatePositive;
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ],
              // Category chips
              const SizedBox(height: 14),
              Text(
                l10n.commonCategory,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: filteredCategories.map((cat) {
                  final selected = cat.id == _categoryId;
                  return ChoiceChip(
                    avatar: Icon(cat.icon, size: 16),
                    label: Text(localizedCategoryName(cat, l10n)),
                    selected: selected,
                    onSelected: (_) => setState(() => _categoryId = cat.id),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),

              // Date picker & Note
              OutlinedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.calendar_today_outlined, size: 18),
                label: Text(
                  l10n.quickAddDateLabel(
                    CurrencyFormatter.formatShortDate(_date, locale: localeTag),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _noteController,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  labelText: l10n.fieldNoteLabel,
                  hintText: l10n.fieldNoteHint,
                  prefixIcon: const Icon(Icons.notes_rounded),
                ),
              ),
              const SizedBox(height: 20),

              // Primary Save action
              FilledButton(
                onPressed: _submitting ? null : _submit,
                child: _submitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.btnSaveTransaction),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
