import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/l10n_extensions.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/finance_api_service.dart';
import '../../../../core/services/receipt_scanner_service.dart';
import '../../../../core/state/finance_ui_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_alert.dart';
import '../../../../core/widgets/searchable_currency_picker.dart';
import '../../../../core/widgets/searchable_option_picker.dart';

/// Opens the Quick Add / Edit Expense bottom sheet.
/// Supports Daily Spending and Travel/Event Groups with category + selection-only
/// payment method tags and live transaction-locked FX preview.
Future<void> showQuickAddExpenseSheet(
  BuildContext context, {
  String? presetGroupId,
  ExpenseItem? existingExpense,
  VoidCallback? onDeleted,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => QuickAddExpenseSheet(
      presetGroupId: presetGroupId,
      existingExpense: existingExpense,
      onDeleted: onDeleted,
    ),
  );
}

class QuickAddExpenseSheet extends ConsumerStatefulWidget {
  const QuickAddExpenseSheet({
    super.key,
    this.presetGroupId,
    this.existingExpense,
    this.onDeleted,
  });

  final String? presetGroupId;
  final ExpenseItem? existingExpense;
  final VoidCallback? onDeleted;

  @override
  ConsumerState<QuickAddExpenseSheet> createState() =>
      _QuickAddExpenseSheetState();
}

enum _QuickAddKind { expense, income }

enum _ShareSplitMethod { equal, custom }

class _QuickAddExpenseSheetState extends ConsumerState<QuickAddExpenseSheet> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _titleController = TextEditingController();
  final _sourceController = TextEditingController();
  final _rateController = TextEditingController(text: '1.0000');
  final _noteController = TextEditingController();
  final Map<String, TextEditingController> _customSplitControllers = {};

  _QuickAddKind _kind = _QuickAddKind.expense;
  late ExpenseScope _scope;
  late String _currency;
  late String _categoryId;
  late String _paymentMethodId;
  String? _groupId;
  ExpenseSplitMode _splitMode = ExpenseSplitMode.shared;
  _ShareSplitMethod _shareSplitMethod = _ShareSplitMethod.equal;
  Set<String> _selectedSplitMemberIds = {};
  late DateTime _date;
  bool _submitting = false;
  bool _scanningReceipt = false;
  List<double> _scannedAmountCandidates = const [];

  bool get _isEditing => widget.existingExpense != null;
  bool get _canSwitchToIncome => !_isEditing && widget.presetGroupId == null;
  bool get _isIncomeMode => _canSwitchToIncome && _kind == _QuickAddKind.income;

  @override
  void initState() {
    super.initState();
    final state = ref.read(financeUiProvider);
    final existing = widget.existingExpense;

    if (existing != null) {
      _scope = existing.scope;
      _currency = existing.currency;
      _categoryId = existing.categoryId;
      _paymentMethodId = existing.paymentMethodId;
      _groupId = existing.groupId ??
          (state.groups.isNotEmpty ? state.groups.first.id : null);
      _date = existing.date;
      _amountController.text = existing.currency == 'JPY'
          ? existing.amount.toStringAsFixed(0)
          : existing.amount.toStringAsFixed(2);
      _rateController.text = existing.exchangeRate.toStringAsFixed(4);
      _titleController.text = existing.title;
      _noteController.text = localizedExpenseNote(existing);
      final targetGroup = _groupId != null ? state.groupById(_groupId!) : null;
      _initSplitStateForGroup(targetGroup, existing: existing);
    } else {
      _scope =
          widget.presetGroupId != null ? ExpenseScope.group : ExpenseScope.daily;
      _groupId = widget.presetGroupId ??
          (state.groups.isNotEmpty ? state.groups.first.id : null);
      final presetGroup = _groupId != null ? state.groupById(_groupId!) : null;
      _currency =
          (widget.presetGroupId != null ? presetGroup?.currency : null) ??
              state.baseCurrency;
      _categoryId =
          state.categories.isNotEmpty ? state.categories.first.id : '';
      _paymentMethodId = state.paymentMethods.isNotEmpty
          ? state.paymentMethods.first.id
          : '';
      _date = DateTime.now();
      _syncRateField(state.baseCurrency);
      _initSplitStateForGroup(presetGroup);
    }
  }

  TextEditingController _controllerForMember(String userId) {
    return _customSplitControllers.putIfAbsent(
      userId,
      TextEditingController.new,
    );
  }

  void _initSplitStateForGroup(
    TravelGroup? group, {
    ExpenseItem? existing,
  }) {
    if (group == null || group.mode != GroupMode.shared) {
      _splitMode = ExpenseSplitMode.shared;
      _shareSplitMethod = _ShareSplitMethod.equal;
      _selectedSplitMemberIds = {};
      return;
    }

    final validMemberIds = group.members
        .map((m) => m.userId)
        .where((id) => id.isNotEmpty)
        .toList();
    for (final id in validMemberIds) {
      _controllerForMember(id);
    }

    if (existing != null && existing.groupId == group.id) {
      _splitMode = existing.splitMode;
      if (existing.splitMode == ExpenseSplitMode.shared &&
          existing.splits.isNotEmpty) {
        final amounts = existing.splits.map((s) => s.shareAmount).toList();
        final minAmt = amounts.reduce((a, b) => a < b ? a : b);
        final maxAmt = amounts.reduce((a, b) => a > b ? a : b);
        final isEqualSubset =
            (maxAmt - minAmt).abs() <= 0.02 && amounts.every((a) => a > 0);
        if (isEqualSubset) {
          _shareSplitMethod = _ShareSplitMethod.equal;
          _selectedSplitMemberIds =
              existing.splits.map((s) => s.userId).toSet();
        } else {
          _shareSplitMethod = _ShareSplitMethod.custom;
          _selectedSplitMemberIds = validMemberIds.toSet();
        }
        final byUser = {
          for (final s in existing.splits) s.userId: s.shareAmount,
        };
        for (final id in validMemberIds) {
          final amt = byUser[id] ?? 0.0;
          _controllerForMember(id).text = amt.toStringAsFixed(2);
        }
        return;
      }
    } else {
      _splitMode = ExpenseSplitMode.shared;
    }

    _shareSplitMethod = _ShareSplitMethod.equal;
    _selectedSplitMemberIds = validMemberIds.toSet();
    for (final id in validMemberIds) {
      _controllerForMember(id).clear();
    }
  }

  double _targetGroupAmount(FinanceUiState state, TravelGroup group) {
    final parsedAmount = double.tryParse(_amountController.text.trim()) ?? 0.0;
    final parsedRate = double.tryParse(_rateController.text.trim()) ?? 1.0;
    double raw;
    if (_currency == group.currency) {
      raw = parsedAmount;
    } else if (group.currency == state.baseCurrency) {
      raw = parsedAmount * parsedRate;
    } else {
      raw = parsedAmount * state.rateBetween(_currency, group.currency);
    }
    return double.parse(raw.toStringAsFixed(2));
  }

  List<ExpenseSplitInput> _computeEqualSplitInputs(
    List<String> memberIds,
    double total,
  ) {
    if (memberIds.isEmpty) return const [];
    final totalCents = (total * 100).round();
    final baseCents = totalCents ~/ memberIds.length;
    final remainder = totalCents - (baseCents * memberIds.length);
    return [
      for (var i = 0; i < memberIds.length; i++)
        ExpenseSplitInput(
          userId: memberIds[i],
          shareAmount: (baseCents + (i < remainder ? 1 : 0)) / 100.0,
        ),
    ];
  }

  void _fillCustomSplitsEvenly(TravelGroup group, double targetTotal) {
    final validMemberIds = group.members
        .map((m) => m.userId)
        .where((id) => id.isNotEmpty)
        .toList();
    if (validMemberIds.isEmpty) return;
    final chosen = validMemberIds.where(_selectedSplitMemberIds.contains).toList();
    final recipients = chosen.isNotEmpty ? chosen : validMemberIds;
    final shares = _computeEqualSplitInputs(recipients, targetTotal);
    final byUser = {for (final s in shares) s.userId: s.shareAmount};
    for (final id in validMemberIds) {
      final val = byUser[id] ?? 0.0;
      _controllerForMember(id).text = val.toStringAsFixed(2);
    }
  }

  void _syncRateField(String baseCurrency) {
    final rate = ref.read(financeUiProvider).rateBetween(_currency, baseCurrency);
    _rateController.text = rate.toStringAsFixed(4);
  }

  @override
  void dispose() {
    _amountController.dispose();
    _titleController.dispose();
    _sourceController.dispose();
    _rateController.dispose();
    _noteController.dispose();
    for (final controller in _customSplitControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _pickCategory(FinanceUiState state, String currentId) async {
    final l10n = context.l10n;
    final brightness = Theme.of(context).brightness;
    final picked = await showSearchableOptionSheet<String>(
      context,
      title: l10n.pickerSelectCategory,
      searchHint: l10n.pickerSearchCategoriesHint,
      selectedValue: currentId,
      options: state.categories.map((cat) {
        final localized = localizedCategoryName(cat, l10n);
        return SearchableOption<String>(
          value: cat.id,
          label: localized,
          searchTerms: '${cat.name} $localized',
          icon: cat.icon,
          iconColor: categoryIconInk(cat.color, brightness),
          iconBackground: cat.color.withValues(alpha: 0.14),
        );
      }).toList(),
    );
    if (picked != null && mounted) {
      setState(() => _categoryId = picked.value);
    }
  }

  Future<void> _pickPaymentMethod(
    FinanceUiState state,
    String currentId,
  ) async {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final picked = await showSearchableOptionSheet<String>(
      context,
      title: l10n.pickerSelectPaymentMethod,
      searchHint: l10n.pickerSearchPaymentMethodsHint,
      selectedValue: currentId,
      options: state.paymentMethods.map((pm) {
        final localized = localizedPaymentMethodName(pm, l10n);
        return SearchableOption<String>(
          value: pm.id,
          label: localized,
          searchTerms: '${pm.name} $localized',
          icon: pm.icon,
          iconColor: theme.colorScheme.onPrimaryContainer,
          iconBackground: theme.colorScheme.primaryContainer,
        );
      }).toList(),
    );
    if (picked != null && mounted) {
      setState(() => _paymentMethodId = picked.value);
    }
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

  Future<void> _openScanReceiptPicker() async {
    if (_scanningReceipt || _submitting) return;
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final palette = context.palette;

    final source = await showModalBottomSheet<ReceiptScanSource>(
      context: context,
      useRootNavigator: true,
      useSafeArea: true,
      builder: (sheetCtx) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 38,
                height: 4,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: palette.hairline,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              child: Text(
                l10n.scanReceiptSheetTitle,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 6),
            ListTile(
              key: const ValueKey('scan_receipt_camera_option'),
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(l10n.scanReceiptCamera),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              onTap: () => Navigator.of(sheetCtx).pop(ReceiptScanSource.camera),
            ),
            ListTile(
              key: const ValueKey('scan_receipt_gallery_option'),
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(l10n.scanReceiptGallery),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              onTap: () =>
                  Navigator.of(sheetCtx).pop(ReceiptScanSource.gallery),
            ),
          ],
        ),
      ),
    );

    if (source == null || !mounted) return;
    await _scanReceiptFrom(source);
  }

  Future<void> _scanReceiptFrom(ReceiptScanSource source) async {
    final l10n = context.l10n;
    final state = ref.read(financeUiProvider);

    setState(() => _scanningReceipt = true);
    try {
      final result = await ref.read(receiptScannerProvider).scanReceipt(
            source: source,
            allowedCurrencies: state.availableCurrencies,
          );
      if (!mounted || result == null) return;

      if (!result.hasAnyField) {
        AppAlert.info(context, l10n.scanReceiptNoMatchSnack);
        return;
      }

      setState(() {
        if (result.currency != null &&
            state.availableCurrencies.contains(result.currency)) {
          _currency = result.currency!;
          _syncRateField(state.baseCurrency);
        }
        if (result.amount != null) {
          _amountController.text = CurrencyFormatter.isZeroDecimal(_currency)
              ? result.amount!.toStringAsFixed(0)
              : result.amount!.toStringAsFixed(2);
        }
        _scannedAmountCandidates = result.candidateAmounts;
        if (result.merchantTitle != null &&
            result.merchantTitle!.trim().isNotEmpty) {
          _titleController.text = result.merchantTitle!.trim();
        }
        if (result.date != null) {
          _date = result.date!;
        }
        if (result.suggestedCategoryName != null) {
          final target = result.suggestedCategoryName!.toLowerCase();
          for (final cat in state.categories) {
            if (cat.name.toLowerCase() == target) {
              _categoryId = cat.id;
              break;
            }
          }
        }
        if (result.suggestedPaymentMethodName != null) {
          final target = result.suggestedPaymentMethodName!.toLowerCase();
          for (final pm in state.paymentMethods) {
            if (pm.name.toLowerCase() == target) {
              _paymentMethodId = pm.id;
              break;
            }
          }
        }
      });

      AppAlert.success(context, l10n.scanReceiptFilledSnack);
    } on PlatformException catch (e) {
      if (mounted) {
        final detail = (e.message ?? e.code).trim();
        AppAlert.error(
          context,
          detail.isNotEmpty
              ? '${l10n.scanReceiptFailedSnack} ($detail)'
              : l10n.scanReceiptFailedSnack,
        );
      }
    } catch (e) {
      if (mounted) {
        AppAlert.error(context, '${l10n.scanReceiptFailedSnack} ($e)');
      }
    } finally {
      if (mounted) setState(() => _scanningReceipt = false);
    }
  }

  Future<void> _confirmDelete() async {
    final existing = widget.existingExpense;
    if (existing == null) return;
    final l10n = context.l10n;
    final palette = context.palette;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.deleteExpenseConfirmTitle),
        content: Text(l10n.deleteExpenseConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: palette.expense),
            child: Text(l10n.commonDelete),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      setState(() => _submitting = true);
      try {
        await ref.read(financeUiProvider.notifier).deleteExpense(existing.id);
        if (!mounted) return;
        AppAlert.success(context, l10n.txDeletedSnack);
        Navigator.of(context).pop();
        widget.onDeleted?.call();
      } on ApiException catch (e) {
        if (!mounted) return;
        AppAlert.error(context, e.message);
      } finally {
        if (mounted) setState(() => _submitting = false);
      }
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _submitting) return;
    final l10n = context.l10n;
    final state = ref.read(financeUiProvider);

    if (_isIncomeMode) {
      setState(() => _submitting = true);
      try {
        final amount = double.parse(_amountController.text.trim());
        final rate = _currency == state.baseCurrency
            ? 1.0
            : (double.tryParse(_rateController.text.trim()) ?? 1.0);
        await ref.read(financeUiProvider.notifier).addIncome(
              title: _titleController.text.trim(),
              source: _sourceController.text.trim(),
              amount: amount,
              currency: _currency,
              exchangeRate: rate,
              date: _date,
              note: _noteController.text.trim(),
            );
        if (mounted) {
          AppAlert.success(context, l10n.snackIncomeSaved);
          Navigator.of(context).pop();
        }
      } on ApiException catch (e) {
        if (mounted) {
          AppAlert.error(context, e.message);
        }
      } catch (_) {
        if (mounted) {
          AppAlert.error(context, 'Failed to save income.');
        }
      } finally {
        if (mounted) setState(() => _submitting = false);
      }
      return;
    }

    if (_scope == ExpenseScope.group && _groupId == null) {
      AppAlert.error(context, l10n.snackSelectGroupFirst);
      return;
    }

    final effectiveCategoryId =
        state.categories.any((c) => c.id == _categoryId)
            ? _categoryId
            : (state.categories.isNotEmpty ? state.categories.first.id : '');
    final effectivePaymentMethodId =
        state.paymentMethods.any((pm) => pm.id == _paymentMethodId)
            ? _paymentMethodId
            : (state.paymentMethods.isNotEmpty
                ? state.paymentMethods.first.id
                : '');

    if (effectiveCategoryId.isEmpty || effectivePaymentMethodId.isEmpty) {
      AppAlert.info(
        context,
        'Categories and payment methods are still loading.',
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      final amount = double.parse(_amountController.text.trim());
      final rate = _currency == state.baseCurrency
          ? 1.0
          : (double.tryParse(_rateController.text.trim()) ?? 1.0);
      final title = _titleController.text.trim();
      final note = _noteController.text.trim();

      ExpenseSplitMode effectiveSplitMode = ExpenseSplitMode.shared;
      List<ExpenseSplitInput>? splitInputs;
      if (_scope == ExpenseScope.group && _groupId != null) {
        final selectedGroup = state.groupById(_groupId!);
        if (selectedGroup != null && selectedGroup.mode == GroupMode.shared) {
          effectiveSplitMode = _splitMode;
          final validMemberIds = selectedGroup.members
              .map((m) => m.userId)
              .where((id) => id.isNotEmpty)
              .toList();
          if (effectiveSplitMode == ExpenseSplitMode.shared &&
              validMemberIds.length > 1) {
            final targetGroupTotal = _targetGroupAmount(state, selectedGroup);
            if (_shareSplitMethod == _ShareSplitMethod.equal) {
              final chosen = validMemberIds
                  .where(_selectedSplitMemberIds.contains)
                  .toList();
              if (chosen.isEmpty) {
                if (mounted) {
                  setState(() => _submitting = false);
                  AppAlert.error(context, l10n.splitValidationSelectMember);
                }
                return;
              }
              if (chosen.length < validMemberIds.length) {
                splitInputs =
                    _computeEqualSplitInputs(chosen, targetGroupTotal);
              }
            } else {
              var allocated = 0.0;
              final customList = <ExpenseSplitInput>[];
              for (final uid in validMemberIds) {
                final rawText = _controllerForMember(uid).text.trim();
                final val = rawText.isEmpty ? 0.0 : double.tryParse(rawText);
                if (val == null || val < 0) {
                  if (mounted) {
                    setState(() => _submitting = false);
                    AppAlert.error(context, l10n.validationNonNegativeAmount);
                  }
                  return;
                }
                final rounded = double.parse(val.toStringAsFixed(2));
                allocated += rounded;
                if (rounded > 0) {
                  customList.add(
                    ExpenseSplitInput(userId: uid, shareAmount: rounded),
                  );
                }
              }
              if ((allocated - targetGroupTotal).abs() > 0.005 ||
                  customList.isEmpty) {
                if (mounted) {
                  setState(() => _submitting = false);
                  AppAlert.error(
                    context,
                    l10n.splitValidationMustMatchTotal(
                      CurrencyFormatter.format(
                        targetGroupTotal,
                        selectedGroup.currency,
                      ),
                    ),
                  );
                }
                return;
              }
              splitInputs = customList;
            }
          }
        }
      }

      final notifier = ref.read(financeUiProvider.notifier);
      if (_isEditing) {
        await notifier.updateExpense(
          id: widget.existingExpense!.id,
          scope: _scope,
          amount: amount,
          currency: _currency,
          exchangeRate: rate,
          categoryId: effectiveCategoryId,
          paymentMethodId: effectivePaymentMethodId,
          groupId: _scope == ExpenseScope.group ? _groupId : null,
          date: _date,
          title: title,
          note: note,
          splitMode: effectiveSplitMode,
          splits: splitInputs,
        );
      } else {
        await notifier.addExpense(
          scope: _scope,
          amount: amount,
          currency: _currency,
          exchangeRate: rate,
          categoryId: effectiveCategoryId,
          paymentMethodId: effectivePaymentMethodId,
          groupId: _scope == ExpenseScope.group ? _groupId : null,
          date: _date,
          title: title,
          note: note,
          splitMode: effectiveSplitMode,
          splits: splitInputs,
        );
      }

      if (mounted) {
        AppAlert.success(
          context,
          _isEditing ? l10n.snackExpenseUpdated : l10n.snackExpenseSaved,
        );
        Navigator.of(context).pop();
      }
    } on ApiException catch (e) {
      if (mounted) {
        AppAlert.error(context, e.message);
      }
    } catch (_) {
      if (mounted) {
        AppAlert.error(context, 'Failed to save expense.');
      }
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
    final isTravelScope = !_isIncomeMode && _scope == ExpenseScope.group;
    final incomePresets = [
      l10n.incomePresetPartTime,
      l10n.incomePresetFreelance,
      l10n.incomePresetBonus,
      l10n.incomePresetAllowance,
      l10n.incomePresetInvestment,
      l10n.incomePresetOther,
    ];

    // Ensure selected IDs remain valid even if a custom item was deleted.
    final effectiveCategoryId =
        state.categories.any((c) => c.id == _categoryId)
            ? _categoryId
            : (state.categories.isNotEmpty ? state.categories.first.id : '');
    final effectivePaymentMethodId =
        state.paymentMethods.any((pm) => pm.id == _paymentMethodId)
            ? _paymentMethodId
            : (state.paymentMethods.isNotEmpty
                ? state.paymentMethods.first.id
                : '');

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
                  width: 38,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: palette.hairline,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),

              // Sheet header
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _isEditing
                          ? l10n.quickAddEditTitle
                          : (_isIncomeMode
                              ? l10n.incomeAddTitle
                              : l10n.quickAddTitle),
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  if (_isEditing)
                    IconButton(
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
              const SizedBox(height: 12),

              // Expense vs. Extra Income toggle (for fresh non-group quick adds)
              if (_canSwitchToIncome) ...[
                SegmentedButton<_QuickAddKind>(
                  key: const ValueKey('quick_add_kind_toggle'),
                  segments: [
                    ButtonSegment(
                      value: _QuickAddKind.expense,
                      label: Text(l10n.quickAddTypeExpense),
                      icon: const Icon(Icons.arrow_upward_rounded, size: 17),
                    ),
                    ButtonSegment(
                      value: _QuickAddKind.income,
                      label: Text(l10n.quickAddTypeIncome),
                      icon: const Icon(Icons.trending_up_rounded, size: 17),
                    ),
                  ],
                  selected: {_kind},
                  onSelectionChanged: (selection) {
                    setState(() {
                      _kind = selection.first;
                      if (_kind == _QuickAddKind.income) {
                        _currency = state.baseCurrency;
                        _syncRateField(state.baseCurrency);
                      }
                    });
                  },
                ),
                const SizedBox(height: 10),
              ],

              // Quick source presets when recording Extra Income
              if (_isIncomeMode) ...[
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final preset in incomePresets)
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
              ] else ...[
                // Strict Daily Spending vs. Travel/Group Scope selector
                SegmentedButton<ExpenseScope>(
                  segments: [
                    ButtonSegment(
                      value: ExpenseScope.daily,
                      label: Text(l10n.scopeDailyUse),
                      icon: const Icon(Icons.today_outlined, size: 17),
                    ),
                    ButtonSegment(
                      value: ExpenseScope.group,
                      label: Text(l10n.scopeTravelGroup),
                      icon: const Icon(Icons.luggage_outlined, size: 17),
                    ),
                  ],
                  selected: {_scope},
                  onSelectionChanged: (selection) {
                    setState(() {
                      _scope = selection.first;
                      if (_scope == ExpenseScope.group && _groupId != null) {
                        final grp = state.groupById(_groupId!);
                        if (grp != null) {
                          _currency = grp.currency;
                          _syncRateField(state.baseCurrency);
                          _initSplitStateForGroup(grp);
                        }
                      } else if (_scope == ExpenseScope.daily) {
                        _currency = state.baseCurrency;
                        _syncRateField(state.baseCurrency);
                      }
                    });
                  },
                ),
              ],

              // Travel Group picker when in Travel/Group scope
              if (isTravelScope) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: palette.travelSoft,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.luggage_rounded,
                        size: 16,
                        color: palette.travel,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.groupsSeparateNote,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: palette.travel,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue:
                      state.groups.any((g) => g.id == _groupId) ? _groupId : null,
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
                        _initSplitStateForGroup(grp);
                      }
                    });
                  },
                ),
              ],
              const SizedBox(height: 14),

              // On-device Receipt OCR Scan button (Expense mode only)
              if (!_isIncomeMode) ...[
                OutlinedButton.icon(
                  key: const ValueKey('quick_add_scan_receipt_btn'),
                  onPressed: _scanningReceipt ? null : _openScanReceiptPicker,
                  icon: _scanningReceipt
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.document_scanner_outlined, size: 18),
                  label: Text(
                    _scanningReceipt
                        ? l10n.scanReceiptScanning
                        : l10n.scanReceiptButton,
                  ),
                ),
                const SizedBox(height: 12),
              ],

              // Amount + Currency input pair
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 3,
                    child: TextFormField(
                      controller: _amountController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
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
                    child: SearchableCurrencyField(
                      label: l10n.commonCurrency,
                      value: _currency,
                      currencies: state.availableCurrencies,
                      onChanged: (value) {
                        setState(() {
                          _currency = value;
                          _syncRateField(state.baseCurrency);
                        });
                      },
                    ),
                  ),
                ],
              ),

              // Candidate total chips after scanning a receipt (1-tap switch)
              if (!_isIncomeMode && _scannedAmountCandidates.length > 1) ...[
                const SizedBox(height: 10),
                Column(
                  key: const ValueKey('scan_receipt_candidates_bar'),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.scanReceiptCandidatesLabel,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: palette.inkMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final candidate in _scannedAmountCandidates)
                          FilterChip(
                            label: Text(
                              CurrencyFormatter.format(candidate, _currency),
                              style: const TextStyle(
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                            selected: (parsedAmount - candidate).abs() < 0.005,
                            onSelected: (_) {
                              setState(() {
                                _amountController.text =
                                    CurrencyFormatter.isZeroDecimal(_currency)
                                        ? candidate.toStringAsFixed(0)
                                        : candidate.toStringAsFixed(2);
                              });
                            },
                          ),
                      ],
                    ),
                  ],
                ),
              ],

              // Multi-currency home equivalent preview & locked rate editor
              if (showFxRow) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: palette.fxSoft,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: palette.fx.withValues(alpha: 0.28),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.currency_exchange_rounded,
                            size: 16,
                            color: palette.fx,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              l10n.quickAddFxPreview,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: palette.fx,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Text(
                            '≈ ${CurrencyFormatter.format(parsedAmount * parsedRate, state.baseCurrency)}',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: palette.fx,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _rateController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          labelText: l10n.quickAddExchangeRateTo(
                            _currency,
                            state.baseCurrency,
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
              // Shared Group: Self Pay vs. Share Pay (Equal by selected members or Custom Amounts)
              if (isTravelScope) ...[
                Builder(
                  builder: (context) {
                    final selectedGroup =
                        _groupId != null ? state.groupById(_groupId!) : null;
                    if (selectedGroup == null ||
                        selectedGroup.mode != GroupMode.shared) {
                      return const SizedBox.shrink();
                    }
                    final validMembers = selectedGroup.members
                        .where((m) => m.userId.isNotEmpty)
                        .toList();
                    final targetGroupTotal =
                        _targetGroupAmount(state, selectedGroup);
                    final chosenMembers = validMembers
                        .where(
                          (m) => _selectedSplitMemberIds.contains(m.userId),
                        )
                        .toList();
                    final equalPerPerson = chosenMembers.isNotEmpty
                        ? targetGroupTotal / chosenMembers.length
                        : 0.0;

                    var customAllocated = 0.0;
                    for (final m in validMembers) {
                      customAllocated +=
                          double.tryParse(_controllerForMember(m.userId).text.trim()) ??
                              0.0;
                    }
                    final customDiff = double.parse(
                      (targetGroupTotal - customAllocated).toStringAsFixed(2),
                    );

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 12),
                        Text(
                          l10n.splitPayTypeLabel,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: palette.inkMuted,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        SegmentedButton<ExpenseSplitMode>(
                          key: const ValueKey('group_split_mode_toggle'),
                          segments: [
                            ButtonSegment(
                              value: ExpenseSplitMode.shared,
                              label: Text(l10n.splitModeSharePay),
                              icon: const Icon(Icons.groups_outlined, size: 17),
                            ),
                            ButtonSegment(
                              value: ExpenseSplitMode.self,
                              label: Text(l10n.splitModeSelfPay),
                              icon: const Icon(
                                Icons.person_outline_rounded,
                                size: 17,
                              ),
                            ),
                          ],
                          selected: {_splitMode},
                          onSelectionChanged: (selection) {
                            setState(() => _splitMode = selection.first);
                          },
                        ),
                        const SizedBox(height: 8),
                        if (_splitMode == ExpenseSplitMode.self)
                          Container(
                            key: const ValueKey('split_self_pay_hint_box'),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 9,
                            ),
                            decoration: BoxDecoration(
                              color: palette.ledgerWell,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: palette.hairline),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.person_outline_rounded,
                                  size: 16,
                                  color: palette.inkMuted,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    l10n.splitSelfPayHint,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: palette.inkMuted,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                        else if (validMembers.length > 1)
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: palette.ledgerWell,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: palette.hairline),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                SegmentedButton<_ShareSplitMethod>(
                                  key: const ValueKey(
                                    'share_split_method_toggle',
                                  ),
                                  segments: [
                                    ButtonSegment(
                                      value: _ShareSplitMethod.equal,
                                      label: Text(l10n.splitMethodEqual),
                                    ),
                                    ButtonSegment(
                                      value: _ShareSplitMethod.custom,
                                      label: Text(l10n.splitMethodCustom),
                                    ),
                                  ],
                                  selected: {_shareSplitMethod},
                                  onSelectionChanged: (selection) {
                                    setState(() {
                                      _shareSplitMethod = selection.first;
                                      if (_shareSplitMethod ==
                                          _ShareSplitMethod.custom) {
                                        final allBlank = validMembers.every(
                                          (m) => _controllerForMember(m.userId)
                                              .text
                                              .trim()
                                              .isEmpty,
                                        );
                                        if (allBlank && targetGroupTotal > 0) {
                                          _fillCustomSplitsEvenly(
                                            selectedGroup,
                                            targetGroupTotal,
                                          );
                                        }
                                      }
                                    });
                                  },
                                ),
                                const SizedBox(height: 10),
                                if (_shareSplitMethod ==
                                    _ShareSplitMethod.equal) ...[
                                  Text(
                                    l10n.splitSelectMembersLabel,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: palette.inkMuted,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    children: [
                                      for (final m in validMembers)
                                        FilterChip(
                                          key: ValueKey(
                                            'split_member_chip_${m.userId}',
                                          ),
                                          label: Text(m.name),
                                          selected: _selectedSplitMemberIds
                                              .contains(m.userId),
                                          onSelected: (selected) {
                                            setState(() {
                                              final next = Set<String>.from(
                                                _selectedSplitMemberIds,
                                              );
                                              if (selected) {
                                                next.add(m.userId);
                                              } else if (next.length > 1) {
                                                next.remove(m.userId);
                                              }
                                              _selectedSplitMemberIds = next;
                                            });
                                          },
                                        ),
                                    ],
                                  ),
                                  if (targetGroupTotal > 0 &&
                                      chosenMembers.isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    Text(
                                      l10n.splitEqualPerPerson(
                                        CurrencyFormatter.format(
                                          equalPerPerson,
                                          selectedGroup.currency,
                                        ),
                                        chosenMembers.length,
                                        validMembers.length,
                                      ),
                                      style:
                                          theme.textTheme.labelMedium?.copyWith(
                                        color: palette.travel,
                                        fontWeight: FontWeight.w700,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                  ],
                                ] else ...[
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          l10n.splitCustomHelper(
                                            selectedGroup.currency,
                                            CurrencyFormatter.format(
                                              targetGroupTotal,
                                              selectedGroup.currency,
                                            ),
                                          ),
                                          style: theme.textTheme.labelSmall
                                              ?.copyWith(
                                            color: palette.inkMuted,
                                          ),
                                        ),
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          setState(() {
                                            _fillCustomSplitsEvenly(
                                              selectedGroup,
                                              targetGroupTotal,
                                            );
                                          });
                                        },
                                        style: TextButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          minimumSize: Size.zero,
                                          tapTargetSize:
                                              MaterialTapTargetSize.shrinkWrap,
                                        ),
                                        child: Text(l10n.splitCustomSplitEvenly),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  for (final m in validMembers) ...[
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 8),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            flex: 3,
                                            child: Text(
                                              m.name,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: theme.textTheme.bodyMedium
                                                  ?.copyWith(
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            flex: 2,
                                            child: TextFormField(
                                              key: ValueKey(
                                                'custom_split_field_${m.userId}',
                                              ),
                                              controller:
                                                  _controllerForMember(m.userId),
                                              keyboardType: const TextInputType
                                                  .numberWithOptions(
                                                decimal: true,
                                              ),
                                              onChanged: (_) => setState(() {}),
                                              decoration: InputDecoration(
                                                hintText: '0.00',
                                                prefixText:
                                                    '${CurrencyFormatter.symbolFor(selectedGroup.currency)} ',
                                                isDense: true,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                  if (targetGroupTotal > 0)
                                    Text(
                                      customDiff.abs() <= 0.005
                                          ? l10n.splitCustomMatched(
                                              CurrencyFormatter.format(
                                                targetGroupTotal,
                                                selectedGroup.currency,
                                              ),
                                            )
                                          : (customDiff > 0
                                              ? l10n.splitCustomRemaining(
                                                  CurrencyFormatter.format(
                                                    customDiff,
                                                    selectedGroup.currency,
                                                  ),
                                                )
                                              : l10n.splitCustomOver(
                                                  CurrencyFormatter.format(
                                                    customDiff.abs(),
                                                    selectedGroup.currency,
                                                  ),
                                                )),
                                      style:
                                          theme.textTheme.labelMedium?.copyWith(
                                        color: customDiff.abs() <= 0.005
                                            ? palette.savings
                                            : palette.expense,
                                        fontWeight: FontWeight.w700,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                ],
                              ],
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ],
              const SizedBox(height: 12),

              // Dedicated Expense / Income Name input
              TextFormField(
                key: const ValueKey('quick_add_title_field'),
                controller: _titleController,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                maxLength: 120,
                decoration: InputDecoration(
                  labelText: _isIncomeMode
                      ? l10n.incomeTitleLabel
                      : l10n.fieldExpenseTitleLabel,
                  hintText: _isIncomeMode
                      ? l10n.incomeTitleHint
                      : l10n.fieldExpenseTitleHint,
                  prefixIcon: const Icon(Icons.edit_outlined),
                  counterText: '',
                ),
                validator: _isIncomeMode
                    ? (value) => (value ?? '').trim().isEmpty
                        ? l10n.incomeTitleLabel
                        : null
                    : null,
              ),
              const SizedBox(height: 12),

              if (_isIncomeMode) ...[
                TextFormField(
                  key: const ValueKey('quick_add_source_field'),
                  controller: _sourceController,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.next,
                  maxLength: 60,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: l10n.incomeSourceLabel,
                    prefixIcon: const Icon(Icons.work_outline_rounded),
                    counterText: '',
                  ),
                ),
              ] else ...[
                // Compact Searchable Spending Category Option Field
                Builder(
                  builder: (context) {
                    final selectedCat = state.categoryById(effectiveCategoryId);
                    return SearchableOptionField(
                      key: const ValueKey('quick_add_category_field'),
                      label: l10n.commonCategory,
                      valueLabel: localizedCategoryName(selectedCat, l10n),
                      icon: selectedCat?.icon ?? Icons.category_outlined,
                      iconColor: selectedCat != null
                          ? categoryIconInk(selectedCat.color, theme.brightness)
                          : palette.inkMuted,
                      iconBackground:
                          (selectedCat?.color ?? palette.inkMuted)
                              .withValues(alpha: 0.14),
                      onTap: () => _pickCategory(state, effectiveCategoryId),
                    );
                  },
                ),
                const SizedBox(height: 12),

                // Compact Searchable Payment Method Option Field (selection-only tag)
                Builder(
                  builder: (context) {
                    final selectedPm =
                        state.paymentMethodById(effectivePaymentMethodId);
                    return SearchableOptionField(
                      key: const ValueKey('quick_add_payment_field'),
                      label: l10n.commonPaymentMethod,
                      valueLabel: localizedPaymentMethodName(selectedPm, l10n),
                      icon: selectedPm?.icon ?? Icons.credit_card_outlined,
                      iconColor: theme.colorScheme.onPrimaryContainer,
                      iconBackground: theme.colorScheme.primaryContainer,
                      onTap: () =>
                          _pickPaymentMethod(state, effectivePaymentMethodId),
                    );
                  },
                ),
              ],
              const SizedBox(height: 14),

              // Date & Note
              OutlinedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.calendar_today_outlined, size: 17),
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

              // Primary save button
              FilledButton(
                onPressed: _submitting ? null : _submit,
                child: _submitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        _isIncomeMode
                            ? l10n.btnSaveIncome
                            : (_isEditing
                                ? l10n.btnUpdateExpense
                                : l10n.btnSaveExpense),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
