import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/l10n_extensions.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/state/finance_ui_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/csv_exporter.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/amount_text.dart';
import '../../../../core/widgets/app_alert.dart';
import '../../../../core/widgets/budget_progress_bar.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../../../../core/widgets/searchable_option_picker.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../transactions/presentation/widgets/quick_add_transaction_sheet.dart';
import '../widgets/currency_converter_sheet.dart';
import '../widgets/group_editor_sheet.dart';

enum _GroupPeriodMode { day, week, month, customRange }

enum _GroupSplitFilter { all, sharedOnly, selfOnly }

/// Travel / Event Group Detail screen with committed indigo budget header,
/// custom home-currency FX summary, 6-digit Invitation Number sharing, member
/// splits, and Activity-style searchable/filterable/paginated group expenses.
class GroupDetailScreen extends ConsumerStatefulWidget {
  const GroupDetailScreen({super.key, required this.groupId});

  final String groupId;

  @override
  ConsumerState<GroupDetailScreen> createState() => _GroupDetailScreenState();
}

class _GroupDetailScreenState extends ConsumerState<GroupDetailScreen> {
  static const int _pageSize = 25;

  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  Set<String> _selectedCategoryIds = {};
  Set<String> _selectedPaymentMethodIds = {};
  _GroupSplitFilter _splitFilter = _GroupSplitFilter.all;
  String? _selectedPayerUserId;
  _GroupPeriodMode _periodMode = _GroupPeriodMode.day;
  late DateTime _anchorDate;
  late DateTime _rangeStart;
  late DateTime _rangeEnd;
  int _visibleCount = _pageSize;
  int _latestTotalCount = 0;

  DateTime _defaultAnchorDate() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final existing =
        ref.read(financeUiProvider).expensesForGroup(widget.groupId);
    final hasToday = existing.any(
      (e) =>
          e.date.year == today.year &&
          e.date.month == today.month &&
          e.date.day == today.day,
    );
    if (hasToday || existing.isEmpty) return today;
    final latest = existing.first.date;
    return DateTime(latest.year, latest.month, latest.day);
  }

  @override
  void initState() {
    super.initState();
    _anchorDate = _defaultAnchorDate();
    _rangeStart = DateTime(_anchorDate.year, _anchorDate.month, 1);
    _rangeEnd = _anchorDate;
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
    final anchor = _defaultAnchorDate();
    _searchController.clear();
    setState(() {
      _selectedCategoryIds = {};
      _selectedPaymentMethodIds = {};
      _splitFilter = _GroupSplitFilter.all;
      _selectedPayerUserId = null;
      _periodMode = _GroupPeriodMode.day;
      _anchorDate = anchor;
      _rangeStart = DateTime(anchor.year, anchor.month, 1);
      _rangeEnd = anchor;
      _visibleCount = _pageSize;
    });
  }

  (DateTime, DateTime) _activeDateBounds() {
    switch (_periodMode) {
      case _GroupPeriodMode.day:
        return (_anchorDate, _anchorDate);
      case _GroupPeriodMode.week:
        final monday =
            _anchorDate.subtract(Duration(days: _anchorDate.weekday - 1));
        return (monday, monday.add(const Duration(days: 6)));
      case _GroupPeriodMode.month:
        return (
          DateTime(_anchorDate.year, _anchorDate.month, 1),
          DateTime(_anchorDate.year, _anchorDate.month + 1, 0),
        );
      case _GroupPeriodMode.customRange:
        return _rangeStart.isAfter(_rangeEnd)
            ? (_rangeEnd, _rangeStart)
            : (_rangeStart, _rangeEnd);
    }
  }

  String _activePeriodLabel(BuildContext context, String localeTag) {
    final bounds = _activeDateBounds();
    final l10n = context.l10n;
    switch (_periodMode) {
      case _GroupPeriodMode.day:
        return CurrencyFormatter.formatDayHeader(
          bounds.$1,
          locale: localeTag,
          todayLabel: l10n.commonToday,
          yesterdayLabel: l10n.commonYesterday,
        );
      case _GroupPeriodMode.week:
      case _GroupPeriodMode.month:
      case _GroupPeriodMode.customRange:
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
        case _GroupPeriodMode.day:
          final next = _anchorDate.add(Duration(days: delta));
          _anchorDate = DateTime(next.year, next.month, next.day);
        case _GroupPeriodMode.week:
          final next = _anchorDate.add(Duration(days: delta * 7));
          _anchorDate = DateTime(next.year, next.month, next.day);
        case _GroupPeriodMode.month:
          _anchorDate = DateTime(_anchorDate.year, _anchorDate.month + delta, 1);
        case _GroupPeriodMode.customRange:
          final bounds = _activeDateBounds();
          final spanDays = bounds.$2.difference(bounds.$1).inDays + 1;
          _rangeStart = bounds.$1.add(Duration(days: delta * spanDays));
          _rangeEnd = bounds.$2.add(Duration(days: delta * spanDays));
      }
    });
  }

  Future<void> _pickDateOrRange({bool forceRange = false}) async {
    if (forceRange || _periodMode == _GroupPeriodMode.customRange) {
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
          _periodMode = _GroupPeriodMode.customRange;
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

  Future<void> _pickPayerFilter(TravelGroup group) async {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final options = [
      SearchableOption<String>(
        value: '__clear__',
        label: l10n.txFilterTypeAll,
        searchTerms: 'all ${l10n.txFilterTypeAll}',
        icon: Icons.people_outline_rounded,
        iconColor: theme.colorScheme.onPrimaryContainer,
        iconBackground: theme.colorScheme.primaryContainer,
      ),
      for (final m in group.members)
        if (m.userId.isNotEmpty)
          SearchableOption<String>(
            value: m.userId,
            label: m.name,
            searchTerms: m.name,
            icon: Icons.person_outline_rounded,
            iconColor: theme.colorScheme.onPrimaryContainer,
            iconBackground: theme.colorScheme.primaryContainer,
          ),
    ];
    final picked = await showSearchableOptionSheet<String>(
      context,
      title: l10n.groupFilterSelectPayerTitle,
      searchHint: l10n.groupFilterSearchPayerHint,
      selectedValue: _selectedPayerUserId ?? '__clear__',
      options: options,
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedPayerUserId =
            picked.value == '__clear__' ? null : picked.value;
        _visibleCount = _pageSize;
      });
    }
  }

  Future<void> _confirmLeaveGroup(TravelGroup group) async {
    final l10n = context.l10n;
    final palette = context.palette;
    final confirmed = await showDialog<bool>(
      context: context,
      useRootNavigator: true,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.groupLeaveConfirmTitle(group.name)),
        content: Text(l10n.groupLeaveConfirmBody),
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
            child: Text(l10n.groupLeaveAction),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await ref.read(financeUiProvider.notifier).leaveGroup(group.id);
      if (!mounted) return;
      AppAlert.success(context, l10n.groupLeftSnack);
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/groups');
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      AppAlert.error(context, e.message);
    }
  }

  Future<void> _confirmRemoveMember(
    TravelGroup group,
    GroupMemberSplit member,
  ) async {
    final l10n = context.l10n;
    final palette = context.palette;
    final confirmed = await showDialog<bool>(
      context: context,
      useRootNavigator: true,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.groupRemoveMemberConfirmTitle(member.name)),
        content: Text(l10n.groupRemoveMemberConfirmBody),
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
    try {
      await ref.read(financeUiProvider.notifier).removeGroupMember(
            groupId: group.id,
            userId: member.userId,
          );
      if (!mounted) return;
      AppAlert.success(context, l10n.groupMemberRemovedSnack);
    } on ApiException catch (e) {
      if (!mounted) return;
      AppAlert.error(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(financeUiProvider);
    final group = state.groupById(widget.groupId);
    final theme = Theme.of(context);
    final palette = context.palette;
    final l10n = context.l10n;
    final localeTag = context.localeTag;

    if (group == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.commonGroup)),
        body: EmptyStateView(
          icon: Icons.error_outline_rounded,
          title: l10n.groupDetailNotFoundTitle,
          subtitle: l10n.groupDetailNotFoundSubtitle,
        ),
      );
    }

    final spent = state.spentForGroup(group);
    final sharedSpent = state.sharedSpentForGroup(group);
    final selfPaySpent = state.selfPaySpentForGroup(group);
    final hasBudget = group.budgetAmount > 0;
    final remaining = group.budgetAmount - spent;
    final isOver = hasBudget && remaining < 0;
    final groupHomeCurrency = state.effectiveHomeCurrencyForGroup(group);
    final homeSpent = state.spentForGroupInHomeCurrency(group);
    final isForeign = group.currency != groupHomeCurrency;
    final allGroupExpenses = state.expensesForGroup(group.id);

    final query = _searchController.text.trim().toLowerCase();
    final dateBounds = _activeDateBounds();
    final defaultAnchor = _defaultAnchorDate();
    final isNonDefaultPeriod = _periodMode != _GroupPeriodMode.day ||
        _anchorDate.year != defaultAnchor.year ||
        _anchorDate.month != defaultAnchor.month ||
        _anchorDate.day != defaultAnchor.day;
    final hasActiveFilters = _selectedCategoryIds.isNotEmpty ||
        _selectedPaymentMethodIds.isNotEmpty ||
        _splitFilter != _GroupSplitFilter.all ||
        _selectedPayerUserId != null ||
        isNonDefaultPeriod ||
        query.isNotEmpty;

    final filteredExpenses = allGroupExpenses.where((e) {
      final d = DateTime(e.date.year, e.date.month, e.date.day);
      if (d.isBefore(dateBounds.$1) || d.isAfter(dateBounds.$2)) {
        return false;
      }
      if (_splitFilter == _GroupSplitFilter.sharedOnly &&
          e.splitMode == ExpenseSplitMode.self) {
        return false;
      }
      if (_splitFilter == _GroupSplitFilter.selfOnly &&
          e.splitMode != ExpenseSplitMode.self) {
        return false;
      }
      if (_selectedPayerUserId != null &&
          e.paidByUserId != _selectedPayerUserId) {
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
          localizedCategoryName(cat, l10n).toLowerCase().contains(query) ||
          (pm?.name ?? '').toLowerCase().contains(query) ||
          localizedPaymentMethodName(pm, l10n).toLowerCase().contains(query) ||
          e.currency.toLowerCase().contains(query);
    }).toList();

    _latestTotalCount = filteredExpenses.length;
    final visibleExpenses = filteredExpenses.take(_visibleCount).toList();
    final hasMore = visibleExpenses.length < filteredExpenses.length;
    final remainingCount = filteredExpenses.length - visibleExpenses.length;

    final groupedByDay = <DateTime, List<ExpenseItem>>{};
    for (final item in visibleExpenses) {
      final key = DateTime(item.date.year, item.date.month, item.date.day);
      groupedByDay.putIfAbsent(key, () => []).add(item);
    }
    final sortedDays = groupedByDay.keys.toList()
      ..sort((a, b) => b.compareTo(a));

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

    final isDark = theme.brightness == Brightness.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => showQuickAddExpenseSheet(
            context,
            presetGroupId: group.id,
          ),
          icon: const Icon(Icons.add_rounded),
          label: Text(l10n.groupDetailAddExpense),
        ),
        body: RefreshIndicator(
          onRefresh: () => ref.read(financeUiProvider.notifier).refreshAllData(),
          child: CustomScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
            // Committed Sumi-Indigo Group Budget Header
            SliverToBoxAdapter(
              child: Container(
                decoration: BoxDecoration(
                  color: palette.headerSurface,
                  border: Border(
                    bottom: BorderSide(color: palette.headerBorder, width: 1),
                  ),
                ),
                child: SafeArea(
                  bottom: false,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 960),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(8, 6, 14, 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Top adaptive navigation row
                            Row(
                              children: [
                                BackButton(color: palette.headerOnSurface),
                                Expanded(
                                  child: Semantics(
                                    header: true,
                                    child: Text(
                                      group.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style:
                                          theme.textTheme.titleLarge?.copyWith(
                                        color: palette.headerOnSurface,
                                      ),
                                    ),
                                  ),
                                ),
                                IconButton(
                                  onPressed: () => showCurrencyConverterSheet(
                                    context,
                                    initialFrom: group.currency,
                                    initialTo: groupHomeCurrency,
                                  ),
                                  tooltip: l10n.groupsConverterTooltip,
                                  icon: Icon(
                                    Icons.currency_exchange_rounded,
                                    color: palette.headerOnSurface,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: group.mode == GroupMode.shared
                                        ? palette.headerTravelPillBg
                                        : palette.headerWell,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: group.mode == GroupMode.shared
                                          ? palette.headerTravelPillText
                                              .withValues(alpha: 0.25)
                                          : palette.headerWellBorder,
                                    ),
                                  ),
                                  child: Text(
                                    group.mode == GroupMode.shared
                                        ? l10n.commonShared
                                        : l10n.commonPersonal,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: group.mode == GroupMode.shared
                                          ? palette.headerTravelPillText
                                          : palette.headerOnSurface,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                PopupMenuButton<String>(
                                  key: const ValueKey('group_detail_more_menu'),
                                  tooltip: l10n
                                      .groupsMoreOptionsTooltip(group.name),
                                  icon: Icon(
                                    Icons.more_vert_rounded,
                                    color: palette.headerOnSurface,
                                  ),
                                  onSelected: (action) async {
                                    void leaveAfterDelete() {
                                      if (!context.mounted) return;
                                      if (context.canPop()) {
                                        context.pop();
                                      } else {
                                        context.go('/groups');
                                      }
                                    }

                                    if (action == 'export_csv') {
                                      if (allGroupExpenses.isEmpty) {
                                        AppAlert.info(
                                          context,
                                          l10n.exportCsvEmptySnack,
                                        );
                                        return;
                                      }
                                      final csv =
                                          CsvExporter.buildGroupExpensesCsv(
                                        group: group,
                                        expenses: allGroupExpenses,
                                        state: state,
                                      );
                                      final ok = await ref
                                          .read(csvShareServiceProvider)
                                          .shareCsv(
                                            fileName:
                                                'group_${group.name}.csv',
                                            content: csv,
                                            subject: group.name,
                                          );
                                      if (!context.mounted) return;
                                      if (ok) {
                                        AppAlert.success(
                                          context,
                                          l10n.exportCsvSuccessSnack,
                                        );
                                      } else {
                                        AppAlert.error(
                                          context,
                                          l10n.exportCsvFailedSnack,
                                        );
                                      }
                                    } else if (action == 'edit') {
                                      await showGroupEditorSheet(
                                        context,
                                        existing: group,
                                        onDeleted: leaveAfterDelete,
                                      );
                                    } else if (action == 'leave') {
                                      await _confirmLeaveGroup(group);
                                    } else if (action == 'delete') {
                                      final deleted =
                                          await confirmAndDeleteGroup(
                                        context,
                                        ref,
                                        group,
                                      );
                                      if (deleted) leaveAfterDelete();
                                    }
                                  },
                                  itemBuilder: (context) => [
                                    PopupMenuItem<String>(
                                      value: 'export_csv',
                                      child: Row(
                                        children: [
                                          const Icon(
                                            Icons.file_download_outlined,
                                            size: 18,
                                          ),
                                          const SizedBox(width: 10),
                                          Text(l10n.exportCsvAction),
                                        ],
                                      ),
                                    ),
                                    if (group.isOwner)
                                      PopupMenuItem<String>(
                                        value: 'edit',
                                        child: Row(
                                          children: [
                                            const Icon(
                                              Icons.edit_outlined,
                                              size: 18,
                                            ),
                                            const SizedBox(width: 10),
                                            Text(l10n.commonEdit),
                                          ],
                                        ),
                                      ),
                                    if (!group.isOwner &&
                                        group.mode == GroupMode.shared)
                                      PopupMenuItem<String>(
                                        value: 'leave',
                                        child: Row(
                                          children: [
                                            Icon(
                                              Icons.logout_rounded,
                                              size: 18,
                                              color: palette.expense,
                                            ),
                                            const SizedBox(width: 10),
                                            Text(
                                              l10n.groupLeaveAction,
                                              style: TextStyle(
                                                color: palette.expense,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    if (group.isOwner)
                                      PopupMenuItem<String>(
                                        value: 'delete',
                                        child: Row(
                                          children: [
                                            Icon(
                                              Icons.delete_outline_rounded,
                                              size: 18,
                                              color: palette.expense,
                                            ),
                                            const SizedBox(width: 10),
                                            Text(
                                              l10n.commonDelete,
                                              style: TextStyle(
                                                color: palette.expense,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(10, 10, 4, 0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (group.description.isNotEmpty) ...[
                                    Text(
                                      group.description,
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        color: palette.headerOnSurfaceMuted,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                  ],
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              !hasBudget
                                                  ? l10n.groupDetailTotalSpent
                                                  : (isOver
                                                      ? l10n
                                                          .groupDetailOverBudgetBy
                                                      : l10n
                                                          .groupsRemainingMoney),
                                              style: theme.textTheme.labelMedium
                                                  ?.copyWith(
                                                color: isOver
                                                    ? palette.headerNegativeText
                                                    : palette
                                                        .headerOnSurfaceMuted,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            AmountText(
                                              amount:
                                                  hasBudget ? remaining : spent,
                                              currency: group.currency,
                                              tone: AmountTone.onHeader,
                                              color: isOver
                                                  ? palette.headerNegativeText
                                                  : palette.headerOnSurface,
                                              style: theme
                                                  .textTheme.headlineLarge
                                                  ?.copyWith(fontSize: 30),
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (!hasBudget)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 5,
                                          ),
                                          decoration: BoxDecoration(
                                            color: palette.headerWell,
                                            borderRadius:
                                                BorderRadius.circular(99),
                                            border: Border.all(
                                              color: palette.headerWellBorder,
                                            ),
                                          ),
                                          child: Text(
                                            l10n.groupsNoBudgetBadge,
                                            style: theme.textTheme.labelSmall
                                                ?.copyWith(
                                              color:
                                                  palette.headerOnSurfaceMuted,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        )
                                      else if (isOver)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 5,
                                          ),
                                          decoration: BoxDecoration(
                                            color: palette.headerExpensePillBg,
                                            borderRadius:
                                                BorderRadius.circular(99),
                                          ),
                                          child: Text(
                                            l10n.groupDetailOverBudgetPill,
                                            style: theme.textTheme.labelSmall
                                                ?.copyWith(
                                              color:
                                                  palette.headerExpensePillText,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  if (hasBudget) ...[
                                    const SizedBox(height: 14),
                                    BudgetProgressBar(
                                      spent: spent,
                                      budget: group.budgetAmount,
                                      height: 8,
                                      onDarkHeader: isDark,
                                      trackColor: isDark
                                          ? null
                                          : const Color(0xFFCFD9E6),
                                    ),
                                    const SizedBox(height: 16),

                                    // Starting Budget & Total Spent pair
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _HeaderStatWell(
                                            label:
                                                l10n.groupDetailStartingMoney,
                                            value: CurrencyFormatter.format(
                                              group.budgetAmount,
                                              group.currency,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: _HeaderStatWell(
                                            label: l10n.groupDetailTotalSpent,
                                            value: CurrencyFormatter.format(
                                              spent,
                                              group.currency,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ] else
                                    const SizedBox(height: 6),
                                  if (group.mode == GroupMode.shared &&
                                      spent > 0) ...[
                                    const SizedBox(height: 8),
                                    Row(
                                      key: const ValueKey(
                                        'group_shared_self_breakdown',
                                      ),
                                      children: [
                                        Expanded(
                                          child: _HeaderStatWell(
                                            label: l10n.groupDetailSharedSpent,
                                            value: CurrencyFormatter.format(
                                              sharedSpent,
                                              group.currency,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: _HeaderStatWell(
                                            label: l10n.groupDetailSelfSpent,
                                            value: CurrencyFormatter.format(
                                              selfPaySpent,
                                              group.currency,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                  if (isForeign) ...[
                                    const SizedBox(height: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 9,
                                      ),
                                      decoration: BoxDecoration(
                                        color: palette.headerFxWellBg,
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: palette.headerFxWellBorder,
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.currency_exchange_rounded,
                                            size: 15,
                                            color: palette.headerFxWellText,
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              l10n.groupDetailHomeCurrencySummary(
                                                groupHomeCurrency,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: theme.textTheme.labelMedium
                                                  ?.copyWith(
                                                color: palette.headerFxWellText,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            CurrencyFormatter.format(
                                              homeSpent,
                                              groupHomeCurrency,
                                            ),
                                            style: theme.textTheme.titleSmall
                                                ?.copyWith(
                                              color: palette.headerFxWellText,
                                              fontWeight: FontWeight.w800,
                                              fontFeatures: const [
                                                FontFeature.tabularFigures(),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Body Content
            SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 960),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 18, 16, 104),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // 6-digit Invitation Number Card (Shared groups only)
                        if (group.mode == GroupMode.shared &&
                            group.inviteCode != null) ...[
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: palette.travelSoft,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(
                                      Icons.vpn_key_outlined,
                                      size: 20,
                                      color: palette.travel,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          l10n.groupDetailInviteNumber,
                                          style: theme.textTheme.labelSmall
                                              ?.copyWith(
                                            color: palette.inkMuted,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          _formatInviteCode(group.inviteCode!),
                                          semanticsLabel: group.inviteCode!
                                              .split('')
                                              .join(' '),
                                          style: theme.textTheme.titleLarge
                                              ?.copyWith(
                                            letterSpacing: 2.5,
                                            fontWeight: FontWeight.w800,
                                            fontFeatures: const [
                                              FontFeature.tabularFigures(),
                                            ],
                                          ),
                                        ),
                                        Text(
                                          l10n.groupDetailInviteHint,
                                          style: theme.textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      IconButton.filledTonal(
                                        onPressed: () {
                                          Clipboard.setData(
                                            ClipboardData(
                                              text: group.inviteCode!,
                                            ),
                                          );
                                          AppAlert.success(
                                            context,
                                            l10n.commonCopied,
                                          );
                                        },
                                        tooltip: l10n.commonCopy,
                                        icon: const Icon(
                                          Icons.copy_rounded,
                                          size: 18,
                                        ),
                                      ),
                                      if (group.isOwner)
                                        TextButton(
                                          onPressed: () async {
                                            try {
                                              await ref
                                                  .read(
                                                    financeUiProvider.notifier,
                                                  )
                                                  .regenerateInviteCode(
                                                    group.id,
                                                  );
                                              if (!context.mounted) return;
                                              AppAlert.success(
                                                context,
                                                l10n.groupDetailCodeRegenerated,
                                              );
                                            } on ApiException catch (e) {
                                              if (!context.mounted) return;
                                              AppAlert.error(
                                                context,
                                                e.message,
                                              );
                                            }
                                          },
                                          style: TextButton.styleFrom(
                                            minimumSize: const Size(44, 44),
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                            ),
                                          ),
                                          child: Text(
                                            l10n.groupDetailRegenerateCode,
                                            style: const TextStyle(fontSize: 12),
                                          ),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],

                        // Shared Group Member Split Summary
                        if (group.mode == GroupMode.shared &&
                            group.members.isNotEmpty) ...[
                          SectionHeader(title: l10n.groupDetailSplitSummary),
                          const SizedBox(height: 10),
                          Card(
                            child: Column(
                              children: [
                                for (var i = 0;
                                    i < group.members.length;
                                    i++) ...[
                                  Builder(
                                    builder: (context) {
                                      final m = group.members[i];
                                      final isOwed = m.netBalance >= 0;
                                      return ListTile(
                                        leading: CircleAvatar(
                                          backgroundColor: theme
                                              .colorScheme.primaryContainer,
                                          foregroundColor: theme
                                              .colorScheme.onPrimaryContainer,
                                          child: Text(
                                            m.name.isNotEmpty ? m.name[0] : '?',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                        title: Text(
                                          m.name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        subtitle: Text(
                                          l10n.groupDetailMemberPaidShare(
                                            CurrencyFormatter.format(
                                              m.paid,
                                              group.currency,
                                            ),
                                            CurrencyFormatter.format(
                                              m.share,
                                              group.currency,
                                            ),
                                          ),
                                        ),
                                        trailing: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.end,
                                              children: [
                                                Text(
                                                  isOwed
                                                      ? l10n.groupDetailGetsBack
                                                      : l10n.groupDetailOwes,
                                                  style: theme
                                                      .textTheme.labelSmall
                                                      ?.copyWith(
                                                    color: isOwed
                                                        ? palette.savings
                                                        : palette.expense,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                                AmountText(
                                                  amount: m.netBalance.abs(),
                                                  currency: group.currency,
                                                  tone: isOwed
                                                      ? AmountTone.savings
                                                      : AmountTone.expense,
                                                  style: theme
                                                      .textTheme.bodyMedium
                                                      ?.copyWith(
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            if (group.isOwner &&
                                                m.userId.isNotEmpty &&
                                                m.userId != state.userId)
                                              IconButton(
                                                key: ValueKey(
                                                  'group_remove_member_${m.userId}',
                                                ),
                                                tooltip: l10n
                                                    .groupRemoveMemberTooltip(
                                                  m.name,
                                                ),
                                                icon: Icon(
                                                  Icons
                                                      .person_remove_outlined,
                                                  size: 18,
                                                  color: palette.inkMuted,
                                                ),
                                                onPressed: () =>
                                                    _confirmRemoveMember(
                                                  group,
                                                  m,
                                                ),
                                              ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                  if (i < group.members.length - 1)
                                    const Divider(indent: 68),
                                ],
                                if (group.transfers.isNotEmpty) ...[
                                  const Divider(height: 1),
                                  Container(
                                    key: const ValueKey(
                                      'group_suggested_settlements',
                                    ),
                                    width: double.infinity,
                                    padding: const EdgeInsets.fromLTRB(
                                      16,
                                      10,
                                      16,
                                      12,
                                    ),
                                    color: palette.ledgerWell
                                        .withValues(alpha: 0.65),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          l10n.groupDetailSuggestedSettlement,
                                          style: theme.textTheme.labelSmall
                                              ?.copyWith(
                                            color: palette.inkMuted,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        for (final t in group.transfers)
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              bottom: 4,
                                            ),
                                            child: Row(
                                              children: [
                                                Icon(
                                                  Icons.swap_horiz_rounded,
                                                  size: 16,
                                                  color: palette.travel,
                                                ),
                                                const SizedBox(width: 6),
                                                Expanded(
                                                  child: Text(
                                                    l10n.groupDetailTransferLine(
                                                      t.fromDisplayName,
                                                      t.toDisplayName,
                                                    ),
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: theme
                                                        .textTheme.bodySmall
                                                        ?.copyWith(
                                                      color: palette.inkPrimary,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                AmountText(
                                                  amount: t.amount,
                                                  currency: group.currency,
                                                  tone: AmountTone.neutral,
                                                  style: theme
                                                      .textTheme.labelMedium
                                                      ?.copyWith(
                                                    fontWeight: FontWeight.w800,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],

                        // Group Expenses Ledger (Activity-style search, filters & 10-item pagination)
                        SectionHeader(
                          title: l10n
                              .groupDetailExpensesCount(filteredExpenses.length),
                        ),
                        const SizedBox(height: 10),
                        if (allGroupExpenses.isEmpty)
                          Card(
                            child: EmptyStateView(
                              icon: Icons.receipt_outlined,
                              title: l10n.groupDetailNoExpensesTitle,
                              subtitle: l10n.groupDetailNoExpensesSubtitle,
                              actionLabel: l10n.groupDetailAddExpense,
                              onAction: () => showQuickAddExpenseSheet(
                                context,
                                presetGroupId: group.id,
                              ),
                            ),
                          )
                        else ...[
                          // Search input
                          TextField(
                            key: const ValueKey('group_expenses_search_field'),
                            controller: _searchController,
                            onChanged: (_) =>
                                setState(() => _visibleCount = _pageSize),
                            decoration: InputDecoration(
                              hintText: l10n.groupDetailSearchHint,
                              prefixIcon:
                                  const Icon(Icons.search_rounded, size: 20),
                              suffixIcon: query.isNotEmpty
                                  ? IconButton(
                                      onPressed: () {
                                        _searchController.clear();
                                        setState(
                                          () => _visibleCount = _pageSize,
                                        );
                                      },
                                      icon: const Icon(
                                        Icons.close_rounded,
                                        size: 19,
                                      ),
                                      tooltip: l10n.clearSearchTooltip,
                                    )
                                  : null,
                            ),
                          ),
                          const SizedBox(height: 8),

                          // Period filter chips: Day (default), Week, Month, Range
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                for (final item in [
                                  (_GroupPeriodMode.day, l10n.periodDay),
                                  (_GroupPeriodMode.week, l10n.periodWeek),
                                  (_GroupPeriodMode.month, l10n.periodMonth),
                                  (
                                    _GroupPeriodMode.customRange,
                                    l10n.periodRange
                                  ),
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
                                        if (item.$1 ==
                                            _GroupPeriodMode.customRange) {
                                          _pickDateOrRange(forceRange: true);
                                        }
                                      },
                                    ),
                                  ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 6),
                          Container(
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
                                  icon: const Icon(
                                    Icons.chevron_left_rounded,
                                    size: 20,
                                  ),
                                  constraints: const BoxConstraints(
                                    minWidth: 48,
                                    minHeight: 48,
                                  ),
                                  padding: EdgeInsets.zero,
                                ),
                                Expanded(
                                  child: InkWell(
                                    onTap: _pickDateOrRange,
                                    borderRadius: BorderRadius.circular(8),
                                    child: ConstrainedBox(
                                      constraints: const BoxConstraints(
                                        minHeight: 48,
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.calendar_today_outlined,
                                            size: 15,
                                            color: theme.colorScheme.primary,
                                          ),
                                          const SizedBox(width: 7),
                                          Flexible(
                                            child: Text(
                                              _activePeriodLabel(
                                                context,
                                                localeTag,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: theme
                                                  .textTheme.labelLarge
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
                                IconButton(
                                  onPressed: () => _shiftPeriod(1),
                                  tooltip: l10n.homeNextPeriod,
                                  icon: const Icon(
                                    Icons.chevron_right_rounded,
                                    size: 20,
                                  ),
                                  constraints: const BoxConstraints(
                                    minWidth: 48,
                                    minHeight: 48,
                                  ),
                                  padding: EdgeInsets.zero,
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 6),
                          // Multi-select Category & Payment Method filter row
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: FilterChip(
                                    key: const ValueKey(
                                      'group_category_filter_chip',
                                    ),
                                    avatar: singleSelectedCat != null
                                        ? Icon(
                                            singleSelectedCat.icon,
                                            size: 16,
                                            color: categoryIconInk(
                                              singleSelectedCat.color,
                                              theme.brightness,
                                            ),
                                          )
                                        : const Icon(
                                            Icons.category_outlined,
                                            size: 16,
                                          ),
                                    label: Text(categoryChipLabel),
                                    selected: _selectedCategoryIds.isNotEmpty,
                                    onSelected: (_) =>
                                        _pickCategoryFilter(state),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: FilterChip(
                                    key: const ValueKey(
                                      'group_payment_filter_chip',
                                    ),
                                    avatar: Icon(
                                      singleSelectedPm?.icon ??
                                          Icons.credit_card_outlined,
                                      size: 16,
                                    ),
                                    label: Text(paymentChipLabel),
                                    selected:
                                        _selectedPaymentMethodIds.isNotEmpty,
                                    onSelected: (_) =>
                                        _pickPaymentMethodFilter(state),
                                  ),
                                ),
                                if (group.mode == GroupMode.shared) ...[
                                  Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: FilterChip(
                                      key: const ValueKey(
                                        'group_filter_shared_chip',
                                      ),
                                      avatar: const Icon(
                                        Icons.groups_outlined,
                                        size: 16,
                                      ),
                                      label: Text(l10n.splitModeSharePay),
                                      selected: _splitFilter ==
                                          _GroupSplitFilter.sharedOnly,
                                      onSelected: (selected) {
                                        setState(() {
                                          _splitFilter = selected
                                              ? _GroupSplitFilter.sharedOnly
                                              : _GroupSplitFilter.all;
                                          _visibleCount = _pageSize;
                                        });
                                      },
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: FilterChip(
                                      key: const ValueKey(
                                        'group_filter_self_chip',
                                      ),
                                      avatar: const Icon(
                                        Icons.person_outline_rounded,
                                        size: 16,
                                      ),
                                      label: Text(l10n.splitModeSelfPay),
                                      selected: _splitFilter ==
                                          _GroupSplitFilter.selfOnly,
                                      onSelected: (selected) {
                                        setState(() {
                                          _splitFilter = selected
                                              ? _GroupSplitFilter.selfOnly
                                              : _GroupSplitFilter.all;
                                          _visibleCount = _pageSize;
                                        });
                                      },
                                    ),
                                  ),
                                  if (group.members.length > 1)
                                    Padding(
                                      padding: const EdgeInsets.only(right: 8),
                                      child: Builder(
                                        builder: (context) {
                                          final selectedPayer = group.members
                                              .where(
                                                (m) =>
                                                    m.userId ==
                                                    _selectedPayerUserId,
                                              )
                                              .firstOrNull;
                                          return FilterChip(
                                            key: const ValueKey(
                                              'group_filter_payer_chip',
                                            ),
                                            avatar: const Icon(
                                              Icons.badge_outlined,
                                              size: 16,
                                            ),
                                            label: Text(
                                              selectedPayer?.name ??
                                                  l10n.groupFilterByPayer,
                                            ),
                                            selected:
                                                _selectedPayerUserId != null,
                                            onSelected: (_) =>
                                                _pickPayerFilter(group),
                                          );
                                        },
                                      ),
                                    ),
                                ],
                                if (hasActiveFilters)
                                  TextButton(
                                    onPressed: _resetFilters,
                                    child: Text(l10n.txResetFilters),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),

                          if (sortedDays.isEmpty)
                            Card(
                              child: EmptyStateView(
                                icon: Icons.filter_list_off_rounded,
                                title: l10n.groupDetailFilteredEmptyTitle,
                                subtitle: l10n.groupDetailFilteredEmptySubtitle,
                                actionLabel: l10n.txResetFilters,
                                onAction: _resetFilters,
                              ),
                            )
                          else ...[
                            for (final day in sortedDays) ...[
                              Padding(
                                padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        CurrencyFormatter.formatDayHeader(
                                          day,
                                          locale: localeTag,
                                          todayLabel: l10n.commonToday,
                                          yesterdayLabel: l10n.commonYesterday,
                                        ),
                                        style: theme.textTheme.labelMedium
                                            ?.copyWith(
                                          color: palette.inkMuted,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    AmountText(
                                      amount: -groupedByDay[day]!.fold(
                                        0.0,
                                        (sum, e) =>
                                            sum +
                                            (e.groupAmount ??
                                                (e.amount *
                                                    state.rateBetween(
                                                      e.currency,
                                                      group.currency,
                                                    ))),
                                      ),
                                      currency: group.currency,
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
                                        i < groupedByDay[day]!.length;
                                        i++) ...[
                                      Builder(
                                        builder: (context) {
                                          final tx = groupedByDay[day]![i];
                                          final cat =
                                              state.categoryById(tx.categoryId);
                                          final pm = state.paymentMethodById(
                                            tx.paymentMethodId,
                                          );
                                          final txHomeAmount = state
                                              .expenseAmountInGroupHomeCurrency(
                                            tx,
                                            group,
                                          );
                                          return InkWell(
                                            onTap: () => context.push(
                                              '/transactions/${tx.id}',
                                            ),
                                            child: Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 14,
                                                vertical: 12,
                                              ),
                                              child: Row(
                                                children: [
                                                  Container(
                                                    width: 38,
                                                    height: 38,
                                                    decoration: BoxDecoration(
                                                      color: (cat?.color ??
                                                              palette.inkMuted)
                                                          .withValues(
                                                        alpha: 0.14,
                                                      ),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                        10,
                                                      ),
                                                    ),
                                                    child: Icon(
                                                      cat?.icon ??
                                                          Icons
                                                              .receipt_outlined,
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
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Text(
                                                          localizedExpenseTitle(
                                                            tx,
                                                            l10n,
                                                          ),
                                                          maxLines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                          style: theme.textTheme
                                                              .bodyMedium
                                                              ?.copyWith(
                                                            fontWeight:
                                                                FontWeight.w600,
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                          height: 3,
                                                        ),
                                                        Wrap(
                                                          spacing: 6,
                                                          runSpacing: 4,
                                                          crossAxisAlignment:
                                                              WrapCrossAlignment
                                                                  .center,
                                                          children: [
                                                            Text(
                                                              localizedCategoryName(
                                                                cat,
                                                                l10n,
                                                              ),
                                                              maxLines: 1,
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                              style: theme
                                                                  .textTheme
                                                                  .bodySmall
                                                                  ?.copyWith(
                                                                color: palette
                                                                    .inkMuted,
                                                              ),
                                                            ),
                                                            Container(
                                                              padding:
                                                                  const EdgeInsets
                                                                      .symmetric(
                                                                horizontal: 6,
                                                                vertical: 1.5,
                                                              ),
                                                              decoration:
                                                                  BoxDecoration(
                                                                color: palette
                                                                    .ledgerWell,
                                                                borderRadius:
                                                                    BorderRadius
                                                                        .circular(
                                                                  5,
                                                                ),
                                                              ),
                                                              child: Text(
                                                                localizedPaymentMethodName(
                                                                  pm,
                                                                  l10n,
                                                                ),
                                                                maxLines: 1,
                                                                overflow:
                                                                    TextOverflow
                                                                        .ellipsis,
                                                                style: theme
                                                                    .textTheme
                                                                    .labelSmall
                                                                    ?.copyWith(
                                                                  fontSize:
                                                                      10.5,
                                                                  color: palette
                                                                      .inkMuted,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w600,
                                                                ),
                                                              ),
                                                            ),
                                                            if (group.mode ==
                                                                GroupMode
                                                                    .shared) ...[
                                                              Builder(
                                                                builder:
                                                                    (context) {
                                                                  final isSelf =
                                                                      tx.splitMode ==
                                                                          ExpenseSplitMode
                                                                              .self;
                                                                  final badgeText = isSelf
                                                                      ? l10n
                                                                          .splitModeSelfPay
                                                                      : (tx.splits
                                                                              .isNotEmpty
                                                                          ? l10n.groupExpenseShareCountBadge(
                                                                              tx.splits
                                                                                  .length,
                                                                            )
                                                                          : l10n
                                                                              .splitModeSharePay);
                                                                  return Container(
                                                                    padding:
                                                                        const EdgeInsets
                                                                            .symmetric(
                                                                      horizontal:
                                                                          6,
                                                                      vertical:
                                                                          1.5,
                                                                    ),
                                                                    decoration:
                                                                        BoxDecoration(
                                                                      color: isSelf
                                                                          ? theme
                                                                              .colorScheme
                                                                              .primaryContainer
                                                                          : palette
                                                                              .travelSoft,
                                                                      borderRadius:
                                                                          BorderRadius
                                                                              .circular(
                                                                        5,
                                                                      ),
                                                                    ),
                                                                    child: Text(
                                                                      badgeText,
                                                                      maxLines:
                                                                          1,
                                                                      overflow:
                                                                          TextOverflow
                                                                              .ellipsis,
                                                                      style: theme
                                                                          .textTheme
                                                                          .labelSmall
                                                                          ?.copyWith(
                                                                        fontSize:
                                                                            10.5,
                                                                        color: isSelf
                                                                            ? theme
                                                                                .colorScheme
                                                                                .onPrimaryContainer
                                                                            : palette
                                                                                .travel,
                                                                        fontWeight:
                                                                            FontWeight
                                                                                .w700,
                                                                      ),
                                                                    ),
                                                                  );
                                                                },
                                                              ),
                                                              if (tx
                                                                  .paidByDisplayName
                                                                  .isNotEmpty)
                                                                Text(
                                                                  l10n.groupExpensePaidBy(
                                                                    tx.paidByDisplayName,
                                                                  ),
                                                                  maxLines: 1,
                                                                  overflow:
                                                                      TextOverflow
                                                                          .ellipsis,
                                                                  style: theme
                                                                      .textTheme
                                                                      .labelSmall
                                                                      ?.copyWith(
                                                                    fontSize:
                                                                        10.5,
                                                                    color: palette
                                                                        .inkMuted,
                                                                  ),
                                                                ),
                                                            ],
                                                          ],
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
                                                        amount: -tx.amount,
                                                        currency: tx.currency,
                                                        tone:
                                                            AmountTone.expense,
                                                        style: theme.textTheme
                                                            .bodyMedium
                                                            ?.copyWith(
                                                          fontWeight:
                                                              FontWeight.w700,
                                                        ),
                                                      ),
                                                      if (tx.currency !=
                                                          groupHomeCurrency)
                                                        Text(
                                                          '≈ ${CurrencyFormatter.format(txHomeAmount, groupHomeCurrency)}',
                                                          style: theme.textTheme
                                                              .labelSmall
                                                              ?.copyWith(
                                                            color: palette.fx,
                                                            fontWeight:
                                                                FontWeight.w600,
                                                            fontFeatures:
                                                                const [
                                                              FontFeature
                                                                  .tabularFigures(),
                                                            ],
                                                          ),
                                                        ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                      if (i < groupedByDay[day]!.length - 1)
                                        const Divider(indent: 62),
                                    ],
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                            ],

                            if (filteredExpenses.length > _pageSize)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Column(
                                  children: [
                                    Text(
                                      l10n.listShowingCount(
                                        visibleExpenses.length,
                                        filteredExpenses.length,
                                      ),
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        color: palette.inkMuted,
                                      ),
                                    ),
                                    if (hasMore) ...[
                                      const SizedBox(height: 8),
                                      OutlinedButton.icon(
                                        key: const ValueKey(
                                          'group_load_more_btn',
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
                              ),
                          ],
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }

  static String _formatInviteCode(String raw) {
    if (raw.length == 6) {
      return '${raw.substring(0, 3)} ${raw.substring(3)}';
    }
    return raw;
  }
}

class _HeaderStatWell extends StatelessWidget {
  const _HeaderStatWell({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.palette;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: palette.headerWell,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: palette.headerWellBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              fontSize: 10.5,
              color: palette.headerOnSurfaceMuted,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleSmall?.copyWith(
              color: palette.headerOnSurface,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
