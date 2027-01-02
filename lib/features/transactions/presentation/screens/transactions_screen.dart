import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/l10n_extensions.dart';
import '../../../../core/state/finance_ui_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/csv_exporter.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/amount_text.dart';
import '../../../../core/widgets/app_alert.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../../../../core/widgets/searchable_option_picker.dart';
import '../../../incomes/presentation/widgets/income_editor_sheet.dart';
import '../widgets/quick_add_transaction_sheet.dart';

/// Daily Activity ledger tab: searches and filters strictly DAILY spending and
/// extra incomes (part-time/freelance) grouped cleanly by day.
class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

enum _ActivityPeriodMode { day, week, month, customRange }

enum _ActivityTypeFilter { both, expensesOnly, incomesOnly }

class _ActivityEntry {
  const _ActivityEntry.expense(this.expense) : income = null;
  const _ActivityEntry.income(this.income) : expense = null;

  final ExpenseItem? expense;
  final IncomeItem? income;

  bool get isIncome => income != null;
  DateTime get date => income != null ? income!.date : expense!.date;
  String get sortKey =>
      income != null ? 'inc_${income!.id}' : 'exp_${expense!.id}';
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  static const int _pageSize = 25;

  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  _ActivityTypeFilter _typeFilter = _ActivityTypeFilter.both;
  Set<String> _selectedCategoryIds = {};
  Set<String> _selectedPaymentMethodIds = {};
  _ActivityPeriodMode _periodMode = _ActivityPeriodMode.day;
  late DateTime _anchorDate;
  late DateTime _rangeStart;
  late DateTime _rangeEnd;
  int _visibleCount = _pageSize;
  int _latestTotalCount = 0;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    _anchorDate = today;
    _rangeStart = DateTime(today.year, today.month, 1);
    _rangeEnd = today;
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 24 &&
        _visibleCount < _latestTotalCount) {
      setState(() => _visibleCount += _pageSize);
    }
  }

  void _resetFilters() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    _searchController.clear();
    setState(() {
      _typeFilter = _ActivityTypeFilter.both;
      _selectedCategoryIds = {};
      _selectedPaymentMethodIds = {};
      _periodMode = _ActivityPeriodMode.day;
      _anchorDate = today;
      _rangeStart = DateTime(today.year, today.month, 1);
      _rangeEnd = today;
      _visibleCount = _pageSize;
    });
  }

  (DateTime, DateTime) _activeDateBounds() {
    switch (_periodMode) {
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

  String _activePeriodLabel(BuildContext context, String localeTag) {
    final bounds = _activeDateBounds();
    final l10n = context.l10n;
    switch (_periodMode) {
      case _ActivityPeriodMode.day:
        return CurrencyFormatter.formatDayHeader(
          bounds.$1,
          locale: localeTag,
          todayLabel: l10n.commonToday,
          yesterdayLabel: l10n.commonYesterday,
        );
      case _ActivityPeriodMode.week:
      case _ActivityPeriodMode.month:
      case _ActivityPeriodMode.customRange:
        return CurrencyFormatter.formatDateRange(
          bounds.$1,
          bounds.$2,
          locale: localeTag,
        );
    }
  }

  void _shiftPeriod(int delta) {
    setState(() {
      _visibleCount = _pageSize;
      switch (_periodMode) {
        case _ActivityPeriodMode.day:
          final next = _anchorDate.add(Duration(days: delta));
          _anchorDate = DateTime(next.year, next.month, next.day);
        case _ActivityPeriodMode.week:
          final next = _anchorDate.add(Duration(days: delta * 7));
          _anchorDate = DateTime(next.year, next.month, next.day);
        case _ActivityPeriodMode.month:
          _anchorDate = DateTime(_anchorDate.year, _anchorDate.month + delta, 1);
        case _ActivityPeriodMode.customRange:
          final bounds = _activeDateBounds();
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
        start: bounds.$1,
        end: bounds.$2,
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
          _visibleCount = _pageSize;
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
        _visibleCount = _pageSize;
      });
    }
  }

  Future<void> _pickCategoryFilter(FinanceUiState state) async {
    final l10n = context.l10n;
    final brightness = Theme.of(context).brightness;

    final picked = await showSearchableMultiOptionSheet<String>(
      context,
      title: l10n.pickerSelectCategory,
      searchHint: l10n.pickerSearchCategoriesHint,
      selectedValues: _selectedCategoryIds,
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
      setState(() {
        _selectedCategoryIds = picked;
        _visibleCount = _pageSize;
      });
    }
  }

  Future<void> _pickPaymentMethodFilter(FinanceUiState state) async {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    final picked = await showSearchableMultiOptionSheet<String>(
      context,
      title: l10n.pickerSelectPaymentMethod,
      searchHint: l10n.pickerSearchPaymentMethodsHint,
      selectedValues: _selectedPaymentMethodIds,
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
      setState(() {
        _selectedPaymentMethodIds = picked;
        _visibleCount = _pageSize;
      });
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
    final now = DateTime.now();

    final dateBounds = _activeDateBounds();
    final isNonDefaultPeriod = _periodMode != _ActivityPeriodMode.day ||
        _anchorDate.year != now.year ||
        _anchorDate.month != now.month ||
        _anchorDate.day != now.day;
    final hasActiveFilters = _typeFilter != _ActivityTypeFilter.both ||
        _selectedCategoryIds.isNotEmpty ||
        _selectedPaymentMethodIds.isNotEmpty ||
        isNonDefaultPeriod ||
        query.isNotEmpty;

    final filteredExpenses = _typeFilter == _ActivityTypeFilter.incomesOnly
        ? const <ExpenseItem>[]
        : state.allDailyExpenses.where((e) {
            final d = DateTime(e.date.year, e.date.month, e.date.day);
            if (d.isBefore(dateBounds.$1) || d.isAfter(dateBounds.$2)) {
              return false;
            }
            if (_selectedCategoryIds.isNotEmpty &&
                !_selectedCategoryIds.contains(e.categoryId)) {
              return false;
            }
            if (_selectedPaymentMethodIds.isNotEmpty &&
                !_selectedPaymentMethodIds.contains(e.paymentMethodId)) {
              return false;
            }
            if (query.isEmpty) return true;

            final cat = state.categoryById(e.categoryId);
            final pm = state.paymentMethodById(e.paymentMethodId);
            return e.title.toLowerCase().contains(query) ||
                e.note.toLowerCase().contains(query) ||
                localizedExpenseTitle(e, l10n).toLowerCase().contains(query) ||
                (cat?.name ?? '').toLowerCase().contains(query) ||
                localizedCategoryName(cat, l10n)
                    .toLowerCase()
                    .contains(query) ||
                (pm?.name ?? '').toLowerCase().contains(query) ||
                localizedPaymentMethodName(pm, l10n)
                    .toLowerCase()
                    .contains(query) ||
                e.currency.toLowerCase().contains(query);
          }).toList();

    final includeIncomes = _typeFilter != _ActivityTypeFilter.expensesOnly &&
        _selectedCategoryIds.isEmpty &&
        _selectedPaymentMethodIds.isEmpty;
    final filteredIncomes = !includeIncomes
        ? const <IncomeItem>[]
        : state.allIncomes.where((inc) {
            final d = DateTime(inc.date.year, inc.date.month, inc.date.day);
            if (d.isBefore(dateBounds.$1) || d.isAfter(dateBounds.$2)) {
              return false;
            }
            if (query.isEmpty) return true;
            return inc.title.toLowerCase().contains(query) ||
                inc.source.toLowerCase().contains(query) ||
                inc.note.toLowerCase().contains(query) ||
                inc.currency.toLowerCase().contains(query) ||
                l10n.incomeBadgeLabel.toLowerCase().contains(query);
          }).toList();

    final filteredEntries = <_ActivityEntry>[
      for (final e in filteredExpenses) _ActivityEntry.expense(e),
      for (final i in filteredIncomes) _ActivityEntry.income(i),
    ]..sort((a, b) {
        final cmp = b.date.compareTo(a.date);
        if (cmp != 0) return cmp;
        return b.sortKey.compareTo(a.sortKey);
      });

    _latestTotalCount = filteredEntries.length;
    final visibleItems = filteredEntries.take(_visibleCount).toList();
    final hasMore = visibleItems.length < filteredEntries.length;
    final remainingCount = filteredEntries.length - visibleItems.length;

    final grouped = <DateTime, List<_ActivityEntry>>{};
    for (final item in visibleItems) {
      final key = DateTime(item.date.year, item.date.month, item.date.day);
      grouped.putIfAbsent(key, () => []).add(item);
    }
    final sortedDays = grouped.keys.toList()..sort((a, b) => b.compareTo(a));

    final singleSelectedCat = _selectedCategoryIds.length == 1
        ? state.categoryById(_selectedCategoryIds.first)
        : null;
    final singleSelectedPm = _selectedPaymentMethodIds.length == 1
        ? state.paymentMethodById(_selectedPaymentMethodIds.first)
        : null;

    final categoryChipLabel = _selectedCategoryIds.isEmpty
        ? l10n.txFilterByCategory
        : singleSelectedCat != null
            ? localizedCategoryName(singleSelectedCat, l10n)
            : l10n.txFilterCategoriesCount(_selectedCategoryIds.length);
    final paymentChipLabel = _selectedPaymentMethodIds.isEmpty
        ? l10n.txFilterByPaymentMethod
        : singleSelectedPm != null
            ? localizedPaymentMethodName(singleSelectedPm, l10n)
            : l10n.txFilterPaymentMethodsCount(
                _selectedPaymentMethodIds.length,
              );

    final filteredExpenseTotal =
        filteredExpenses.fold(0.0, (sum, e) => sum + e.baseAmount);
    final filteredIncomeTotal =
        filteredIncomes.fold(0.0, (sum, i) => sum + i.baseAmount);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.txTitle),
        actions: [
          if (filteredEntries.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (filteredIncomeTotal > 0)
                      AmountText(
                        amount: filteredIncomeTotal,
                        currency: state.baseCurrency,
                        tone: AmountTone.savings,
                        showSign: true,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    if (filteredIncomeTotal > 0 && filteredExpenseTotal > 0)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Text(
                          '·',
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: palette.inkMuted,
                          ),
                        ),
                      ),
                    if (filteredExpenseTotal > 0 || filteredIncomeTotal == 0)
                      AmountText(
                        amount: filteredExpenseTotal,
                        currency: state.baseCurrency,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: palette.inkMuted,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          IconButton(
            key: const ValueKey('activity_export_csv_btn'),
            tooltip: l10n.exportCsvTooltip,
            icon: const Icon(Icons.file_download_outlined, size: 21),
            onPressed: () async {
              if (filteredEntries.isEmpty) {
                AppAlert.info(context, l10n.exportCsvEmptySnack);
                return;
              }
              final csv = CsvExporter.buildDailyActivityCsv(
                expenses: filteredExpenses,
                incomes: filteredIncomes,
                state: state,
              );
              final label =
                  'daily_activity_${dateBounds.$1.year}_${dateBounds.$1.month.toString().padLeft(2, '0')}_${dateBounds.$1.day.toString().padLeft(2, '0')}.csv';
              final ok = await ref.read(csvShareServiceProvider).shareCsv(
                    fileName: label,
                    content: csv,
                    subject: l10n.txTitle,
                  );
              if (!context.mounted) return;
              if (ok) {
                AppAlert.success(context, l10n.exportCsvSuccessSnack);
              } else {
                AppAlert.error(context, l10n.exportCsvFailedSnack);
              }
            },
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
                  onChanged: (_) => setState(() => _visibleCount = _pageSize),
                  decoration: InputDecoration(
                    hintText: l10n.txSearchHint,
                    prefixIcon: const Icon(Icons.search_rounded, size: 20),
                    suffixIcon: query.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _visibleCount = _pageSize);
                            },
                            icon: const Icon(Icons.close_rounded, size: 19),
                            tooltip: l10n.clearSearchTooltip,
                          )
                        : null,
                  ),
                ),
              ),

              // Period & Date Range Filter Bar: Day (default, today), Week, Month, Range
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                child: Row(
                  children: [
                    for (final item in [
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
                            setState(() {
                              _periodMode = item.$1;
                              _visibleCount = _pageSize;
                            });
                            if (item.$1 == _ActivityPeriodMode.customRange) {
                              _pickDateOrRange(forceRange: true);
                            }
                          },
                        ),
                      ),
                  ],
                ),
              ),

              // Compact Interactive Period Stepper (always shown: Month / Day / Week / Range)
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
                              '${l10n.homePickDateTooltip}: ${_activePeriodLabel(context, localeTag)}',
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
                                      _activePeriodLabel(context, localeTag),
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

              // Secondary Filter Row: Category & Payment + Income / Expenses toggles
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 2),
                child: Row(
                  children: [
                    if (_typeFilter != _ActivityTypeFilter.incomesOnly) ...[
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          key: const ValueKey('activity_category_filter_chip'),
                          avatar: singleSelectedCat != null
                              ? Icon(
                                  singleSelectedCat.icon,
                                  size: 16,
                                  color: categoryIconInk(
                                    singleSelectedCat.color,
                                    theme.brightness,
                                  ),
                                )
                              : const Icon(Icons.category_outlined, size: 16),
                          label: Text(categoryChipLabel),
                          selected: _selectedCategoryIds.isNotEmpty,
                          onSelected: (_) => _pickCategoryFilter(state),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          key: const ValueKey('activity_payment_filter_chip'),
                          avatar: Icon(
                            singleSelectedPm?.icon ??
                                Icons.credit_card_outlined,
                            size: 16,
                          ),
                          label: Text(paymentChipLabel),
                          selected: _selectedPaymentMethodIds.isNotEmpty,
                          onSelected: (_) => _pickPaymentMethodFilter(state),
                        ),
                      ),
                    ],
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        key: const ValueKey('activity_type_incomes_chip'),
                        avatar: Icon(
                          Icons.trending_up_rounded,
                          size: 16,
                          color: _typeFilter == _ActivityTypeFilter.incomesOnly
                              ? palette.savings
                              : null,
                        ),
                        label: Text(l10n.txFilterTypeIncomes),
                        selected:
                            _typeFilter == _ActivityTypeFilter.incomesOnly,
                        onSelected: (selected) {
                          setState(() {
                            _typeFilter = selected
                                ? _ActivityTypeFilter.incomesOnly
                                : _ActivityTypeFilter.both;
                            if (selected) {
                              _selectedCategoryIds = {};
                              _selectedPaymentMethodIds = {};
                            }
                            _visibleCount = _pageSize;
                          });
                        },
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        key: const ValueKey('activity_type_expenses_chip'),
                        avatar: const Icon(
                          Icons.arrow_upward_rounded,
                          size: 16,
                        ),
                        label: Text(l10n.txFilterTypeExpenses),
                        selected:
                            _typeFilter == _ActivityTypeFilter.expensesOnly,
                        onSelected: (selected) {
                          setState(() {
                            _typeFilter = selected
                                ? _ActivityTypeFilter.expensesOnly
                                : _ActivityTypeFilter.both;
                            _visibleCount = _pageSize;
                          });
                        },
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

              // Chronological daily ledger (paginated 10 items at a time)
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
                          controller: _scrollController,
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 104),
                          itemCount: sortedDays.length +
                              (filteredEntries.length > _pageSize ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (index == sortedDays.length) {
                              return Padding(
                                padding: const EdgeInsets.only(
                                  top: 4,
                                  bottom: 12,
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      l10n.listShowingCount(
                                        visibleItems.length,
                                        filteredEntries.length,
                                      ),
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        color: palette.inkMuted,
                                      ),
                                    ),
                                    if (hasMore) ...[
                                      const SizedBox(height: 8),
                                      OutlinedButton.icon(
                                        key: const ValueKey(
                                          'activity_load_more_btn',
                                        ),
                                        onPressed: () => setState(
                                          () => _visibleCount += _pageSize,
                                        ),
                                        icon: const Icon(
                                          Icons.expand_more_rounded,
                                          size: 18,
                                        ),
                                        label: Text(
                                          l10n.listLoadMore(
                                            remainingCount.clamp(1, _pageSize),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              );
                            }

                            final day = sortedDays[index];
                            final items = grouped[day]!;
                            final dayExpenseSum = items.fold(
                              0.0,
                              (sum, entry) =>
                                  sum + (entry.expense?.baseAmount ?? 0.0),
                            );
                            final dayIncomeSum = items.fold(
                              0.0,
                              (sum, entry) =>
                                  sum + (entry.income?.baseAmount ?? 0.0),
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
                                        if (dayIncomeSum > 0)
                                          AmountText(
                                            amount: dayIncomeSum,
                                            currency: state.baseCurrency,
                                            tone: AmountTone.savings,
                                            showSign: true,
                                            style: theme.textTheme.labelMedium
                                                ?.copyWith(
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        if (dayIncomeSum > 0 &&
                                            dayExpenseSum > 0)
                                          const SizedBox(width: 10),
                                        if (dayExpenseSum > 0 ||
                                            dayIncomeSum == 0)
                                          AmountText(
                                            amount: -dayExpenseSum,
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
                                          if (items[i].isIncome)
                                            _ActivityIncomeTile(
                                              income: items[i].income!,
                                              state: state,
                                              onTap: () =>
                                                  showIncomeEditorSheet(
                                                context,
                                                existingIncome:
                                                    items[i].income!,
                                              ),
                                            )
                                          else
                                            _ActivityExpenseTile(
                                              expense: items[i].expense!,
                                              state: state,
                                              onTap: () => context.push(
                                                '/transactions/${items[i].expense!.id}',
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

class _ActivityIncomeTile extends StatelessWidget {
  const _ActivityIncomeTile({
    required this.income,
    required this.state,
    required this.onTap,
  });

  final IncomeItem income;
  final FinanceUiState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.palette;
    final l10n = context.l10n;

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
                color: palette.savingsSoft,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.trending_up_rounded,
                size: 19,
                color: palette.savings,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    income.title,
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
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1.5,
                        ),
                        decoration: BoxDecoration(
                          color: palette.savingsSoft,
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          l10n.incomeBadgeLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontSize: 10.5,
                            color: palette.savings,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (income.source.trim().isNotEmpty)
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
                            income.source.trim(),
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
                  amount: income.amount,
                  currency: income.currency,
                  tone: AmountTone.savings,
                  showSign: true,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (income.currency != state.baseCurrency)
                  Text(
                    '≈ ${CurrencyFormatter.format(income.baseAmount, state.baseCurrency)}',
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
