import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/l10n_extensions.dart';
import '../../../../core/state/finance_ui_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/amount_text.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../../../../core/widgets/searchable_option_picker.dart';
import '../widgets/quick_add_transaction_sheet.dart';

/// Daily Activity ledger tab: searches and filters strictly DAILY spending by
/// category and selection-only payment method, grouped cleanly by day.
class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

enum _ActivityPeriodMode { all, day, week, month, customRange }

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  final _searchController = TextEditingController();
  String? _selectedCategoryId;
  String? _selectedPaymentMethodId;
  _ActivityPeriodMode _periodMode = _ActivityPeriodMode.all;
  late DateTime _anchorDate;
  late DateTime _rangeStart;
  late DateTime _rangeEnd;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    _anchorDate = today;
    _rangeStart = DateTime(today.year, today.month, 1);
    _rangeEnd = today;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _resetFilters() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    _searchController.clear();
    setState(() {
      _selectedCategoryId = null;
      _selectedPaymentMethodId = null;
      _periodMode = _ActivityPeriodMode.all;
      _anchorDate = today;
      _rangeStart = DateTime(today.year, today.month, 1);
      _rangeEnd = today;
    });
  }

  (DateTime, DateTime)? _activeDateBounds() {
    switch (_periodMode) {
      case _ActivityPeriodMode.all:
        return null;
      case _ActivityPeriodMode.day:
        return (_anchorDate, _anchorDate);
      case _ActivityPeriodMode.week:
        final monday =
            _anchorDate.subtract(Duration(days: _anchorDate.weekday - 1));
        return (monday, monday.add(const Duration(days: 6)));
      case _ActivityPeriodMode.month:
        return (
          DateTime(_anchorDate.year, _anchorDate.month, 1),
          DateTime(_anchorDate.year, _anchorDate.month + 1, 0),
        );
      case _ActivityPeriodMode.customRange:
        return _rangeStart.isAfter(_rangeEnd)
            ? (_rangeEnd, _rangeStart)
            : (_rangeStart, _rangeEnd);
    }
  }

  String _activePeriodLabel(String localeTag) {
    final bounds = _activeDateBounds();
    if (bounds == null) return '';
    switch (_periodMode) {
      case _ActivityPeriodMode.all:
        return '';
      case _ActivityPeriodMode.day:
        return CurrencyFormatter.formatShortDate(bounds.$1, locale: localeTag);
      case _ActivityPeriodMode.week:
      case _ActivityPeriodMode.customRange:
        return CurrencyFormatter.formatDateRange(
          bounds.$1,
          bounds.$2,
          locale: localeTag,
        );
      case _ActivityPeriodMode.month:
        return CurrencyFormatter.formatMonth(_anchorDate, locale: localeTag);
    }
  }

  void _shiftPeriod(int delta) {
    setState(() {
      switch (_periodMode) {
        case _ActivityPeriodMode.all:
          break;
        case _ActivityPeriodMode.day:
          final next = _anchorDate.add(Duration(days: delta));
          _anchorDate = DateTime(next.year, next.month, next.day);
        case _ActivityPeriodMode.week:
          final next = _anchorDate.add(Duration(days: delta * 7));
          _anchorDate = DateTime(next.year, next.month, next.day);
        case _ActivityPeriodMode.month:
          _anchorDate = DateTime(_anchorDate.year, _anchorDate.month + delta, 1);
        case _ActivityPeriodMode.customRange:
          final bounds = _activeDateBounds()!;
          final spanDays = bounds.$2.difference(bounds.$1).inDays + 1;
          _rangeStart = bounds.$1.add(Duration(days: delta * spanDays));
          _rangeEnd = bounds.$2.add(Duration(days: delta * spanDays));
      }
    });
  }

  Future<void> _pickDateOrRange({bool forceRange = false}) async {
    if (forceRange || _periodMode == _ActivityPeriodMode.customRange) {
      final bounds = _activeDateBounds();
      final initial = DateTimeRange(
        start: bounds?.$1 ?? _rangeStart,
        end: bounds?.$2 ?? _rangeEnd,
      );
      final picked = await showDateRangePicker(
        context: context,
        firstDate: DateTime(2020),
        lastDate: DateTime(2035),
        initialDateRange: initial,
      );
      if (picked != null && mounted) {
        final s =
            DateTime(picked.start.year, picked.start.month, picked.start.day);
        final e = DateTime(picked.end.year, picked.end.month, picked.end.day);
        setState(() {
          _rangeStart = s.isAfter(e) ? e : s;
          _rangeEnd = s.isAfter(e) ? s : e;
          _periodMode = _ActivityPeriodMode.customRange;
        });
      }
      return;
    }

    final picked = await showDatePicker(
      context: context,
      initialDate: _anchorDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null && mounted) {
      setState(() {
        _anchorDate = DateTime(picked.year, picked.month, picked.day);
      });
    }
  }

  Future<void> _pickCategoryFilter(FinanceUiState state) async {
    final l10n = context.l10n;
    final brightness = Theme.of(context).brightness;

    final picked = await showSearchableOptionSheet<String?>(
      context,
      title: l10n.pickerSelectCategory,
      searchHint: l10n.pickerSearchCategoriesHint,
      selectedValue: _selectedCategoryId,
      options: [
        SearchableOption<String?>(
          value: null,
          label: l10n.commonAllCategories,
          searchTerms: l10n.commonAllCategories,
          icon: Icons.all_inclusive_rounded,
        ),
        for (final cat in state.categories)
          SearchableOption<String?>(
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
      setState(() => _selectedCategoryId = picked.value);
    }
  }

  Future<void> _pickPaymentMethodFilter(FinanceUiState state) async {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    final picked = await showSearchableOptionSheet<String?>(
      context,
      title: l10n.pickerSelectPaymentMethod,
      searchHint: l10n.pickerSearchPaymentMethodsHint,
      selectedValue: _selectedPaymentMethodId,
      options: [
        SearchableOption<String?>(
          value: null,
          label: l10n.commonAllPaymentMethods,
          searchTerms: l10n.commonAllPaymentMethods,
          icon: Icons.all_inclusive_rounded,
        ),
        for (final pm in state.paymentMethods)
          SearchableOption<String?>(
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
      setState(() => _selectedPaymentMethodId = picked.value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(financeUiProvider);
    final theme = Theme.of(context);
    final palette = context.palette;
    final l10n = context.l10n;
    final localeTag = context.localeTag;
    final query = _searchController.text.trim().toLowerCase();

    final dateBounds = _activeDateBounds();
    final hasActiveFilters = _selectedCategoryId != null ||
        _selectedPaymentMethodId != null ||
        dateBounds != null ||
        query.isNotEmpty;

    final filtered = state.allDailyExpenses.where((e) {
      if (dateBounds != null) {
        final d = DateTime(e.date.year, e.date.month, e.date.day);
        if (d.isBefore(dateBounds.$1) || d.isAfter(dateBounds.$2)) {
          return false;
        }
      }
      if (_selectedCategoryId != null && e.categoryId != _selectedCategoryId) {
        return false;
      }
      if (_selectedPaymentMethodId != null &&
          e.paymentMethodId != _selectedPaymentMethodId) {
        return false;
      }
      if (query.isEmpty) return true;

      final cat = state.categoryById(e.categoryId);
      final pm = state.paymentMethodById(e.paymentMethodId);
      return e.title.toLowerCase().contains(query) ||
          e.note.toLowerCase().contains(query) ||
          localizedExpenseTitle(e, l10n).toLowerCase().contains(query) ||
          (cat?.name ?? '').toLowerCase().contains(query) ||
          localizedCategoryName(cat, l10n).toLowerCase().contains(query) ||
          (pm?.name ?? '').toLowerCase().contains(query) ||
          localizedPaymentMethodName(pm, l10n).toLowerCase().contains(query) ||
          e.currency.toLowerCase().contains(query);
    }).toList();

    final grouped = <DateTime, List<ExpenseItem>>{};
    for (final item in filtered) {
      final key = DateTime(item.date.year, item.date.month, item.date.day);
      grouped.putIfAbsent(key, () => []).add(item);
    }
    final sortedDays = grouped.keys.toList()..sort((a, b) => b.compareTo(a));

    final selectedCat = _selectedCategoryId != null
        ? state.categoryById(_selectedCategoryId!)
        : null;
    final selectedPm = _selectedPaymentMethodId != null
        ? state.paymentMethodById(_selectedPaymentMethodId!)
        : null;

    final filteredTotal = filtered.fold(0.0, (sum, e) => sum + e.baseAmount);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.txTitle),
        actions: [
          if (filtered.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: AmountText(
                  amount: filteredTotal,
                  currency: state.baseCurrency,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: palette.inkMuted,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Search input
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
                child: TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: l10n.txSearchHint,
                    prefixIcon: const Icon(Icons.search_rounded, size: 20),
                    suffixIcon: query.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() {});
                            },
                            icon: const Icon(Icons.close_rounded, size: 19),
                            tooltip: l10n.clearSearchTooltip,
                          )
                        : null,
                  ),
                ),
              ),

              // Period & Date Range Filter Bar: All, Day, Week, Month, Range
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                child: Row(
                  children: [
                    for (final item in [
                      (_ActivityPeriodMode.all, l10n.txFilterAll),
                      (_ActivityPeriodMode.day, l10n.periodDay),
                      (_ActivityPeriodMode.week, l10n.periodWeek),
                      (_ActivityPeriodMode.month, l10n.periodMonth),
                      (_ActivityPeriodMode.customRange, l10n.periodRange),
                    ])
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          showCheckmark: false,
                          label: Text(item.$2),
                          selected: _periodMode == item.$1,
                          onSelected: (_) {
                            setState(() => _periodMode = item.$1);
                            if (item.$1 == _ActivityPeriodMode.customRange) {
                              _pickDateOrRange(forceRange: true);
                            }
                          },
                        ),
                      ),
                  ],
                ),
              ),

              // Compact Interactive Period Stepper (shown when Day / Week / Month / Range is active)
              if (_periodMode != _ActivityPeriodMode.all)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 4),
                  child: Container(
                    decoration: BoxDecoration(
                      color: palette.ledgerSheet,
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(color: palette.hairline),
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () => _shiftPeriod(-1),
                          tooltip: l10n.homePrevPeriod,
                          icon: const Icon(Icons.chevron_left_rounded, size: 20),
                          constraints: const BoxConstraints(
                            minWidth: 48,
                            minHeight: 48,
                          ),
                          padding: EdgeInsets.zero,
                        ),
                        Expanded(
                          child: Semantics(
                            button: true,
                            label:
                                '${l10n.homePickDateTooltip}: ${_activePeriodLabel(localeTag)}',
                            child: InkWell(
                              onTap: _pickDateOrRange,
                              borderRadius: BorderRadius.circular(8),
                              child: ConstrainedBox(
                                constraints:
                                    const BoxConstraints(minHeight: 48),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.calendar_today_outlined,
                                      size: 15,
                                      color: theme.colorScheme.primary,
                                    ),
                                    const SizedBox(width: 7),
                                    Flexible(
                                      child: Text(
                                        _activePeriodLabel(localeTag),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.labelLarge
                                            ?.copyWith(
                                          color: palette.inkPrimary,
                                          fontWeight: FontWeight.w700,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => _shiftPeriod(1),
                          tooltip: l10n.homeNextPeriod,
                          icon:
                              const Icon(Icons.chevron_right_rounded, size: 20),
                          constraints: const BoxConstraints(
                            minWidth: 48,
                            minHeight: 48,
                          ),
                          padding: EdgeInsets.zero,
                        ),
                      ],
                    ),
                  ),
                ),

              // Secondary Filter Row: Category & Payment Method searchable pickers
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 2),
                child: Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        avatar: selectedCat != null
                            ? Icon(
                                selectedCat.icon,
                                size: 16,
                                color: categoryIconInk(
                                  selectedCat.color,
                                  theme.brightness,
                                ),
                              )
                            : const Icon(Icons.category_outlined, size: 16),
                        label: Text(
                          selectedCat != null
                              ? localizedCategoryName(selectedCat, l10n)
                              : l10n.txFilterByCategory,
                        ),
                        selected: selectedCat != null,
                        onSelected: (_) => _pickCategoryFilter(state),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        avatar: Icon(
                          selectedPm?.icon ?? Icons.credit_card_outlined,
                          size: 16,
                        ),
                        label: Text(
                          selectedPm != null
                              ? localizedPaymentMethodName(selectedPm, l10n)
                              : l10n.txFilterByPaymentMethod,
                        ),
                        selected: selectedPm != null,
                        onSelected: (_) => _pickPaymentMethodFilter(state),
                      ),
                    ),
                    if (hasActiveFilters)
                      TextButton(
                        onPressed: _resetFilters,
                        child: Text(l10n.txResetFilters),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),

              // Chronological daily ledger
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () =>
                      ref.read(financeUiProvider.notifier).refreshAllData(),
                  child: sortedDays.isEmpty
                      ? CustomScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          slivers: [
                            SliverFillRemaining(
                              hasScrollBody: false,
                              child: EmptyStateView(
                                icon: Icons.filter_list_off_rounded,
                                title: l10n.txEmptyTitle,
                                subtitle: l10n.txEmptySubtitle,
                                actionLabel: hasActiveFilters
                                    ? l10n.txResetFilters
                                    : l10n.homeAddExpense,
                                onAction: hasActiveFilters
                                    ? _resetFilters
                                    : () => showQuickAddExpenseSheet(context),
                              ),
                            ),
                          ],
                        )
                      : ListView.builder(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 104),
                        itemCount: sortedDays.length,
                        itemBuilder: (context, index) {
                          final day = sortedDays[index];
                          final items = grouped[day]!;
                          final daySum = items.fold(
                            0.0,
                            (sum, e) => sum + e.baseAmount,
                          );

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                      4, 0, 4, 8),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          CurrencyFormatter.formatDayHeader(
                                            day,
                                            locale: localeTag,
                                            todayLabel: l10n.commonToday,
                                            yesterdayLabel:
                                                l10n.commonYesterday,
                                          ),
                                          style: theme.textTheme.labelMedium
                                              ?.copyWith(
                                            color: palette.inkMuted,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      AmountText(
                                        amount: -daySum,
                                        currency: state.baseCurrency,
                                        style: theme.textTheme.labelMedium
                                            ?.copyWith(
                                          color: palette.inkMuted,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Card(
                                  child: Column(
                                    children: [
                                      for (var i = 0;
                                          i < items.length;
                                          i++) ...[
                                        _ActivityExpenseTile(
                                          expense: items[i],
                                          state: state,
                                          onTap: () => context.push(
                                            '/transactions/${items[i].id}',
                                          ),
                                        ),
                                        if (i < items.length - 1)
                                          const Divider(indent: 62),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActivityExpenseTile extends StatelessWidget {
  const _ActivityExpenseTile({
    required this.expense,
    required this.state,
    required this.onTap,
  });

  final ExpenseItem expense;
  final FinanceUiState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.palette;
    final l10n = context.l10n;
    final category = state.categoryById(expense.categoryId);
    final method = state.paymentMethodById(expense.paymentMethodId);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: (category?.color ?? palette.inkMuted)
                    .withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                category?.icon ?? Icons.receipt_outlined,
                size: 19,
                color: category != null
                    ? categoryIconInk(category.color, theme.brightness)
                    : palette.inkMuted,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    localizedExpenseTitle(expense, l10n),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        localizedCategoryName(category, l10n),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: palette.inkMuted,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1.5,
                        ),
                        decoration: BoxDecoration(
                          color: palette.ledgerWell,
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          localizedPaymentMethodName(method, l10n),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontSize: 10.5,
                            color: palette.inkMuted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                AmountText(
                  amount: -expense.amount,
                  currency: expense.currency,
                  tone: AmountTone.expense,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (expense.currency != state.baseCurrency)
                  Text(
                    '≈ ${CurrencyFormatter.format(expense.baseAmount, state.baseCurrency)}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: palette.inkMuted,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
