import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/l10n_extensions.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/state/finance_ui_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/amount_text.dart';
import '../../../../core/widgets/app_alert.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../../../../core/widgets/searchable_currency_picker.dart';
import '../../../../core/widgets/searchable_option_picker.dart';

/// Manage customizable recurring/fixed monthly spending items (rent, mobile fee,
/// electricity, water, installments, or any custom monthly bill).
/// Active items auto-apply into Daily Spending each month and can be edited per month.
class FixedExpensesScreen extends ConsumerWidget {
  const FixedExpensesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(financeUiProvider);
    final notifier = ref.read(financeUiProvider.notifier);
    final theme = Theme.of(context);
    final palette = context.palette;
    final l10n = context.l10n;

    final activeCount = state.fixedExpenses.where((f) => f.active).length;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.fixedExpensesTitle)),
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('add_fixed_expense_fab'),
        onPressed: () => _showEditorSheet(context),
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.fixedExpensesAddTitle),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 104),
            children: [
              // Summary card
              Container(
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
                      l10n.fixedExpensesSummaryLabel,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: palette.headerOnSurfaceMuted,
                      ),
                    ),
                    const SizedBox(height: 4),
                    AmountText(
                      amount: state.activeFixedExpensesMonthlyTotal,
                      currency: state.baseCurrency,
                      tone: AmountTone.onHeader,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.profileFixedExpensesSubtitle(activeCount),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: palette.headerOnSurfaceMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              if (state.fixedExpenses.isEmpty)
                Card(
                  child: EmptyStateView(
                    icon: Icons.event_repeat_rounded,
                    title: l10n.fixedExpensesEmptyTitle,
                    subtitle: l10n.fixedExpensesEmptySubtitle,
                    actionLabel: l10n.fixedExpensesAddTitle,
                    onAction: () => _showEditorSheet(context),
                  ),
                )
              else
                Card(
                  child: Column(
                    children: [
                      for (var i = 0; i < state.fixedExpenses.length; i++) ...[
                        Builder(
                          builder: (context) {
                            final item = state.fixedExpenses[i];
                            final cat = state.categoryById(item.categoryId);
                            final pm =
                                state.paymentMethodById(item.paymentMethodId);
                            return InkWell(
                              onTap: () =>
                                  _showEditorSheet(context, existing: item),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 38,
                                      height: 38,
                                      decoration: BoxDecoration(
                                        color: (cat?.color ?? palette.inkMuted)
                                            .withValues(alpha: 0.14),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Icon(
                                        cat?.icon ?? Icons.event_repeat_rounded,
                                        size: 19,
                                        color: cat != null
                                            ? categoryIconInk(
                                                cat.color,
                                                theme.brightness,
                                              )
                                            : palette.inkMuted,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Flexible(
                                                child: Text(
                                                  item.title,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: theme
                                                      .textTheme.bodyMedium
                                                      ?.copyWith(
                                                    fontWeight: FontWeight.w600,
                                                    color: item.active
                                                        ? null
                                                        : palette.inkMuted,
                                                  ),
                                                ),
                                              ),
                                              if (!item.active) ...[
                                                const SizedBox(width: 6),
                                                Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                    horizontal: 6,
                                                    vertical: 1.5,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: palette.ledgerWell,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                      5,
                                                    ),
                                                  ),
                                                  child: Text(
                                                    l10n.fixedExpensesPausedBadge,
                                                    style: theme
                                                        .textTheme.labelSmall
                                                        ?.copyWith(
                                                      fontSize: 10,
                                                      color: palette.inkMuted,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '${l10n.fixedExpensesDayBadge(item.dayOfMonth)} · ${localizedCategoryName(cat, l10n)} · ${localizedPaymentMethodName(pm, l10n)}',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: theme.textTheme.bodySmall,
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        AmountText(
                                          amount: item.amount,
                                          currency: item.currency,
                                          style: theme.textTheme.bodyMedium
                                              ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                            color: item.active
                                                ? null
                                                : palette.inkMuted,
                                          ),
                                        ),
                                        Switch.adaptive(
                                          value: item.active,
                                          onChanged: (next) async {
                                            try {
                                              await notifier.updateFixedExpense(
                                                id: item.id,
                                                active: next,
                                              );
                                            } on ApiException catch (e) {
                                              if (context.mounted) {
                                                AppAlert.error(
                                                  context,
                                                  e.message,
                                                );
                                              }
                                            }
                                          },
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                        if (i < state.fixedExpenses.length - 1)
                          const Divider(indent: 62),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showEditorSheet(
    BuildContext context, {
    FixedExpenseItem? existing,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _FixedExpenseEditorSheet(existing: existing),
    );
  }
}

class _FixedExpenseEditorSheet extends ConsumerStatefulWidget {
  const _FixedExpenseEditorSheet({this.existing});

  final FixedExpenseItem? existing;

  @override
  ConsumerState<_FixedExpenseEditorSheet> createState() =>
      _FixedExpenseEditorSheetState();
}

class _FixedExpenseEditorSheetState
    extends ConsumerState<_FixedExpenseEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _dayController = TextEditingController();
  final _noteController = TextEditingController();

  late String _categoryId;
  late String _paymentMethodId;
  late String _currency;
  late bool _active;
  bool _submitting = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final state = ref.read(financeUiProvider);
    final existing = widget.existing;
    if (existing != null) {
      _titleController.text = existing.title;
      _amountController.text =
          CurrencyFormatter.isZeroDecimal(existing.currency)
              ? existing.amount.toStringAsFixed(0)
              : existing.amount.toStringAsFixed(2);
      _dayController.text = existing.dayOfMonth.toString();
      _noteController.text = existing.note;
      _categoryId = existing.categoryId;
      _paymentMethodId = existing.paymentMethodId;
      _currency = existing.currency;
      _active = existing.active;
    } else {
      _dayController.text = '1';
      final billsCat = state.categories
          .where((c) => c.name.toLowerCase() == 'bills')
          .firstOrNull;
      _categoryId = billsCat?.id ??
          (state.categories.isNotEmpty ? state.categories.first.id : '');
      _paymentMethodId = state.paymentMethods.isNotEmpty
          ? state.paymentMethods.first.id
          : '';
      _currency = state.baseCurrency;
      _active = true;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _dayController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _applyPreset(String label, {String? preferredCategoryName}) {
    final state = ref.read(financeUiProvider);
    setState(() {
      _titleController.text = label;
      if (preferredCategoryName != null) {
        final match = state.categories
            .where(
              (c) =>
                  c.name.toLowerCase() == preferredCategoryName.toLowerCase(),
            )
            .firstOrNull;
        if (match != null) {
          _categoryId = match.id;
        }
      }
    });
  }

  Future<void> _pickCategory(FinanceUiState state) async {
    final l10n = context.l10n;
    final brightness = Theme.of(context).brightness;
    final picked = await showSearchableOptionSheet<String>(
      context,
      title: l10n.pickerSelectCategory,
      searchHint: l10n.pickerSearchCategoriesHint,
      selectedValue: _categoryId,
      options: [
        for (final cat in state.categories)
          SearchableOption<String>(
            value: cat.id,
            label: localizedCategoryName(cat, l10n),
            searchTerms: '${cat.name} ${localizedCategoryName(cat, l10n)}',
            icon: cat.icon,
            iconColor: categoryIconInk(cat.color, brightness),
            iconBackground: cat.color.withValues(alpha: 0.14),
          ),
      ],
    );
    if (picked != null && mounted) {
      setState(() => _categoryId = picked.value);
    }
  }

  Future<void> _pickPaymentMethod(FinanceUiState state) async {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final picked = await showSearchableOptionSheet<String>(
      context,
      title: l10n.pickerSelectPaymentMethod,
      searchHint: l10n.pickerSearchPaymentMethodsHint,
      selectedValue: _paymentMethodId,
      options: [
        for (final pm in state.paymentMethods)
          SearchableOption<String>(
            value: pm.id,
            label: localizedPaymentMethodName(pm, l10n),
            searchTerms: '${pm.name} ${localizedPaymentMethodName(pm, l10n)}',
            icon: pm.icon,
            iconColor: theme.colorScheme.onPrimaryContainer,
            iconBackground: theme.colorScheme.primaryContainer,
          ),
      ],
    );
    if (picked != null && mounted) {
      setState(() => _paymentMethodId = picked.value);
    }
  }

  Future<void> _submit() async {
    if (_submitting || !_formKey.currentState!.validate()) return;
    final notifier = ref.read(financeUiProvider.notifier);
    final l10n = context.l10n;
    final amount = double.parse(_amountController.text.trim());
    final day = int.parse(_dayController.text.trim());

    setState(() => _submitting = true);
    try {
      if (_isEditing) {
        await notifier.updateFixedExpense(
          id: widget.existing!.id,
          categoryId: _categoryId,
          paymentMethodId: _paymentMethodId,
          title: _titleController.text,
          amount: amount,
          currency: _currency,
          dayOfMonth: day,
          active: _active,
          note: _noteController.text,
        );
        if (!mounted) return;
        AppAlert.success(context, l10n.fixedExpensesUpdatedSnack);
      } else {
        await notifier.addFixedExpense(
          categoryId: _categoryId,
          paymentMethodId: _paymentMethodId,
          title: _titleController.text,
          amount: amount,
          currency: _currency,
          dayOfMonth: day,
          active: _active,
          note: _noteController.text,
        );
        if (!mounted) return;
        AppAlert.success(context, l10n.fixedExpensesCreatedSnack);
      }
      Navigator.of(context).pop();
    } on ApiException catch (e) {
      if (!mounted) return;
      AppAlert.error(context, e.message);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _delete() async {
    final existing = widget.existing;
    if (existing == null || _submitting) return;
    final l10n = context.l10n;
    final palette = context.palette;

    final confirmed = await showDialog<bool>(
      context: context,
      useRootNavigator: true,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.fixedExpensesDeleteTitle(existing.title)),
        content: Text(l10n.fixedExpensesDeleteBody),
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
      await ref
          .read(financeUiProvider.notifier)
          .deleteFixedExpense(existing.id);
      if (!mounted) return;
      AppAlert.success(context, l10n.fixedExpensesDeletedSnack);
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
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    final selectedCat = state.categoryById(_categoryId);
    final selectedPm = state.paymentMethodById(_paymentMethodId);

    final presets = [
      (l10n.fixedPresetRent, 'Bills'),
      (l10n.fixedPresetMobile, 'Network Fee'),
      (l10n.fixedPresetElectric, 'Bills'),
      (l10n.fixedPresetWater, 'Bills'),
      (l10n.fixedPresetInternet, 'Network Fee'),
      (l10n.fixedPresetInstallment, 'Bills'),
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
                      _isEditing
                          ? l10n.fixedExpensesEditTitle
                          : l10n.fixedExpensesAddTitle,
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                    tooltip: l10n.commonClose,
                  ),
                ],
              ),
              if (!_isEditing) ...[
                const SizedBox(height: 10),
                Text(
                  l10n.fixedExpensesPresetsLabel,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: palette.inkMuted,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final preset in presets)
                      ActionChip(
                        label: Text(preset.$1),
                        onPressed: () => _applyPreset(
                          preset.$1,
                          preferredCategoryName: preset.$2,
                        ),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              TextFormField(
                key: const ValueKey('fixed_expense_title_field'),
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: l10n.fieldExpenseTitleLabel,
                  hintText: l10n.fixedPresetRent,
                ),
                validator: (v) => (v ?? '').trim().isEmpty
                    ? l10n.fieldExpenseTitleLabel
                    : null,
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 3,
                    child: TextFormField(
                      key: const ValueKey('fixed_expense_amount_field'),
                      controller: _amountController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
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
                      onChanged: (v) => setState(() => _currency = v),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const ValueKey('fixed_expense_day_field'),
                controller: _dayController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: l10n.fixedExpensesDayOfMonth,
                ),
                validator: (v) {
                  final parsed = int.tryParse((v ?? '').trim());
                  if (parsed == null || parsed < 1 || parsed > 31) {
                    return l10n.validationDayOfMonth;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              SearchableOptionField(
                label: l10n.commonCategory,
                valueLabel: localizedCategoryName(selectedCat, l10n),
                icon: selectedCat?.icon ?? Icons.category_outlined,
                iconColor: selectedCat != null
                    ? categoryIconInk(selectedCat.color, theme.brightness)
                    : palette.inkPrimary,
                iconBackground:
                    selectedCat?.color.withValues(alpha: 0.14) ??
                        palette.ledgerWell,
                onTap: () => _pickCategory(state),
              ),
              const SizedBox(height: 12),
              SearchableOptionField(
                label: l10n.commonPaymentMethod,
                valueLabel: localizedPaymentMethodName(selectedPm, l10n),
                icon: selectedPm?.icon ?? Icons.credit_card_outlined,
                iconColor: theme.colorScheme.onPrimaryContainer,
                iconBackground: theme.colorScheme.primaryContainer,
                onTap: () => _pickPaymentMethod(state),
              ),
              const SizedBox(height: 12),
              Material(
                color: palette.ledgerWell,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: palette.hairline),
                ),
                clipBehavior: Clip.antiAlias,
                child: SwitchListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 2,
                  ),
                  value: _active,
                  onChanged: _submitting
                      ? null
                      : (v) => setState(() => _active = v),
                  title: Text(
                    l10n.fixedExpensesActiveToggle,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              FilledButton(
                key: const ValueKey('fixed_expense_save_btn'),
                onPressed: _submitting ? null : _submit,
                child: _submitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.commonSave),
              ),
              if (_isEditing) ...[
                const SizedBox(height: 10),
                FilledButton.icon(
                  onPressed: _submitting ? null : _delete,
                  style: FilledButton.styleFrom(
                    backgroundColor: palette.actionDestructive,
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.delete_outline_rounded, size: 19),
                  label: Text(l10n.commonDelete),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
