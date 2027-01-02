import 'package:intl/intl.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/l10n_extensions.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/state/finance_ui_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/allocation_strip.dart';
import '../../../../core/widgets/amount_text.dart';
import '../../../../core/widgets/app_alert.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../incomes/presentation/widgets/income_editor_sheet.dart';
import '../../../transactions/presentation/widgets/quick_add_transaction_sheet.dart';

/// Monthly Daily Spending Review (Indigo Pocket Book home surface).
/// Shows the committed sumi-indigo header band with Total Saved, tappable Monthly Revenue,
/// Daily Spending, and unbroken Revenue Allocation Strip above tappable category rows
/// that drill straight into each category's individual receipts.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  Future<void> _showEditMonthlyRevenueSheet(
    BuildContext context,
    FinanceUiState state,
  ) {
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _EditMonthlyRevenueSheet(
        monthKey: state.selectedMonthKey,
        monthDate: state.selectedMonth,
        baseCurrency: state.baseCurrency,
        currentRevenue: state.baseMonthlyRevenue,
        defaultRevenue: state.defaultMonthlyRevenue,
        isDefault: state.isDefaultRevenueForSelectedMonth,
        initialNote: state.selectedMonthRevenueOverride?.note ?? '',
      ),
    );
  }

  Future<void> _showCategoryDetailSheet(
    BuildContext context,
    CategoryItem category,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _CategoryDrillDownSheet(categoryId: category.id),
    );
  }

  Future<void> _showMonthYearPickerSheet(
    BuildContext context,
    FinanceUiNotifier notifier,
    DateTime selectedMonth,
  ) async {
    final picked = await showModalBottomSheet<DateTime>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _MonthYearPickerSheet(initialMonth: selectedMonth),
    );
    if (picked != null) {
      notifier.selectMonth(picked);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(financeUiProvider);
    final notifier = ref.read(financeUiProvider.notifier);
    final theme = Theme.of(context);
    final palette = context.palette;
    final l10n = context.l10n;

    final breakdown = state.dailyCategoryBreakdown;
    final recentDaily = state.dailyExpensesInSelectedMonth.take(4).toList();

    final isDark = theme.brightness == Brightness.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: RefreshIndicator(
          onRefresh: notifier.refreshAllData,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              // Adaptive Indigo Mist (Light) / Twilight Sumi-Indigo (Dark) Monthly Header Band
              SliverToBoxAdapter(
                child: _IndigoMonthlyHeader(
                  state: state,
                  breakdown: breakdown,
                  onPrevMonth: () => notifier.shiftMonth(-1),
                  onNextMonth: () => notifier.shiftMonth(1),
                  onPickMonth: () => _showMonthYearPickerSheet(
                    context,
                    notifier,
                    state.selectedMonth,
                  ),
                  onJumpToCurrentMonth: () {
                    final now = DateTime.now();
                    notifier.selectMonth(DateTime(now.year, now.month, 1));
                  },
                  onEditRevenue: () =>
                      _showEditMonthlyRevenueSheet(context, state),
                ),
              ),

              if (state.isSyncing)
                const SliverToBoxAdapter(
                  child: LinearProgressIndicator(minHeight: 2.5),
                ),

              if (state.syncError != null)
                SliverToBoxAdapter(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 960),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: palette.expenseSoft,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: palette.expense.withValues(alpha: 0.28),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.cloud_off_rounded,
                                size: 18,
                                color: palette.expense,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  state.syncError!,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: palette.expense,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: notifier.refreshAllData,
                                child: Text(l10n.settingsRetryAction),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

            // Ledger Content Body
            SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 960),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 18, 16, 104),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Spending by Category
                        SectionHeader(
                          title: l10n.homeCategoryBreakdown,
                          trailingHint: breakdown.isEmpty
                              ? null
                              : l10n.homeTapCategoryHint,
                        ),
                        const SizedBox(height: 10),
                        if (breakdown.isEmpty)
                          Card(
                            child: EmptyStateView(
                              icon: Icons.pie_chart_outline_rounded,
                              title: l10n.homeNoCategorySpendingTitle,
                              subtitle: l10n.homeNoCategorySpendingSubtitle,
                              actionLabel: l10n.homeAddExpense,
                              onAction: () =>
                                  showQuickAddExpenseSheet(context),
                            ),
                          )
                        else
                          Card(
                            child: Column(
                              children: [
                                for (var i = 0; i < breakdown.length; i++) ...[
                                  _CategoryLedgerRow(
                                    entry: breakdown[i],
                                    baseCurrency: state.baseCurrency,
                                    onTap: () => _showCategoryDetailSheet(
                                      context,
                                      breakdown[i].category,
                                    ),
                                  ),
                                  if (i < breakdown.length - 1)
                                    const Divider(indent: 62),
                                ],
                              ],
                            ),
                          ),

                        // Quiet Daily-vs-Travel Separation Link (48dp min touch height, clear of FAB)
                        const SizedBox(height: 10),
                        Semantics(
                          button: true,
                          child: InkWell(
                            onTap: () => context.go('/groups'),
                            borderRadius: BorderRadius.circular(10),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(minHeight: 48),
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(4, 8, 72, 8),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 7,
                                      height: 7,
                                      decoration: BoxDecoration(
                                        color: palette.travel,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        l10n.homeDailyOnlyHint,
                                        style:
                                            theme.textTheme.bodySmall?.copyWith(
                                          color: palette.inkMuted,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Icon(
                                      Icons.chevron_right_rounded,
                                      size: 16,
                                      color: palette.inkMuted,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),

                        // 6-Month Revenue vs. Spending Trend Card
                        const SizedBox(height: 18),
                        _SixMonthTrendCard(
                          state: state,
                          onSelectMonth: notifier.selectMonth,
                        ),

                        // Recent Daily Activity below the fold
                        if (recentDaily.isNotEmpty) ...[
                          const SizedBox(height: 18),
                          SectionHeader(
                            title: l10n.homeRecentDailyActivity,
                            actionLabel: l10n.homeSeeAll,
                            onAction: () => context.go('/transactions'),
                          ),
                          const SizedBox(height: 10),
                          Card(
                            child: Column(
                              children: [
                                for (var i = 0;
                                    i < recentDaily.length;
                                    i++) ...[
                                  _DailyExpenseRow(
                                    expense: recentDaily[i],
                                    state: state,
                                    onTap: () => context.push(
                                      '/transactions/${recentDaily[i].id}',
                                    ),
                                  ),
                                  if (i < recentDaily.length - 1)
                                    const Divider(indent: 62),
                                ],
                              ],
                            ),
                          ),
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
}

class _IndigoMonthlyHeader extends StatelessWidget {
  const _IndigoMonthlyHeader({
    required this.state,
    required this.breakdown,
    required this.onPrevMonth,
    required this.onNextMonth,
    required this.onPickMonth,
    required this.onJumpToCurrentMonth,
    required this.onEditRevenue,
  });

  final FinanceUiState state;
  final List<CategoryBreakdownEntry> breakdown;
  final VoidCallback onPrevMonth;
  final VoidCallback onNextMonth;
  final VoidCallback onPickMonth;
  final VoidCallback onJumpToCurrentMonth;
  final VoidCallback onEditRevenue;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.palette;
    final l10n = context.l10n;
    final localeTag = context.localeTag;

    final now = DateTime.now();
    final isCurrentMonth = state.selectedMonth.year == now.year &&
        state.selectedMonth.month == now.month;
    final isFutureMonth = state.selectedMonth.year > now.year ||
        (state.selectedMonth.year == now.year &&
            state.selectedMonth.month > now.month);
    final isPositiveSavings = state.monthlyTotalSaved >= 0;
    final spentPct = state.monthlyRevenue <= 0
        ? (state.monthlyDailySpending > 0 ? 100 : 0)
        : ((state.monthlyDailySpending / state.monthlyRevenue) * 100).round();
    final savedRateStr = state.monthlySavingsRate.toStringAsFixed(0);
    final monthText = CurrencyFormatter.formatMonth(
      state.selectedMonth,
      locale: localeTag,
    );

    return Container(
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
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top row: Greeting + Highlighted tappable Month Switcher
                  Builder(
                    builder: (context) {
                      final largeText =
                          MediaQuery.textScalerOf(context).scale(1.0) > 1.25;
                      final greetingWidget = Text(
                        l10n.homeGreeting(state.userName),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: palette.headerOnSurfaceMuted,
                          fontWeight: FontWeight.w600,
                        ),
                      );
                      final monthPillBg = isCurrentMonth
                          ? palette.headerWell
                          : palette.headerTravelPillBg;
                      final monthPillBorder = isCurrentMonth
                          ? theme.colorScheme.primary.withValues(alpha: 0.35)
                          : palette.headerTravelPillText.withValues(alpha: 0.5);
                      final monthPillInk = isCurrentMonth
                          ? palette.headerOnSurface
                          : palette.headerTravelPillText;

                      final monthPill = Container(
                        decoration: BoxDecoration(
                          color: monthPillBg,
                          borderRadius: BorderRadius.circular(11),
                          border: Border.all(
                            color: monthPillBorder,
                            width: isCurrentMonth ? 1.2 : 1.4,
                          ),
                        ),
                        child: Row(
                          mainAxisSize:
                              largeText ? MainAxisSize.max : MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            IconButton(
                              onPressed: onPrevMonth,
                              tooltip: l10n.homePrevMonth,
                              icon: Icon(
                                Icons.chevron_left_rounded,
                                size: 20,
                                color: monthPillInk,
                              ),
                              constraints: const BoxConstraints(
                                minWidth: 44,
                                minHeight: 44,
                              ),
                              padding: EdgeInsets.zero,
                            ),
                            Flexible(
                              child: Semantics(
                                button: true,
                                label:
                                    '${l10n.homePickMonthTooltip}: $monthText',
                                child: InkWell(
                                  key: const ValueKey('home_month_picker_btn'),
                                  onTap: onPickMonth,
                                  borderRadius: BorderRadius.circular(8),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 10,
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Flexible(
                                          child: Text(
                                            monthText,
                                            textAlign: TextAlign.center,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: theme.textTheme.labelLarge
                                                ?.copyWith(
                                              color: monthPillInk,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 2),
                                        Icon(
                                          Icons.keyboard_arrow_down_rounded,
                                          size: 16,
                                          color: monthPillInk,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: onNextMonth,
                              tooltip: l10n.homeNextMonth,
                              icon: Icon(
                                Icons.chevron_right_rounded,
                                size: 20,
                                color: monthPillInk,
                              ),
                              constraints: const BoxConstraints(
                                minWidth: 44,
                                minHeight: 44,
                              ),
                              padding: EdgeInsets.zero,
                            ),
                          ],
                        ),
                      );

                      if (largeText) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            greetingWidget,
                            const SizedBox(height: 8),
                            monthPill,
                          ],
                        );
                      }

                      return Row(
                        children: [
                          Expanded(child: greetingWidget),
                          const SizedBox(width: 8),
                          monthPill,
                        ],
                      );
                    },
                  ),
                  if (!isCurrentMonth) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.history_rounded,
                          size: 14,
                          color: palette.headerTravelPillText,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            isFutureMonth
                                ? l10n.homeViewingFutureMonth
                                : l10n.homeViewingPastMonth,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: palette.headerTravelPillText,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        TextButton.icon(
                          key: const ValueKey('home_back_to_current_month_btn'),
                          onPressed: onJumpToCurrentMonth,
                          style: TextButton.styleFrom(
                            foregroundColor: palette.headerOnSurface,
                            backgroundColor: palette.headerWell,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            minimumSize: const Size(0, 32),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(99),
                              side: BorderSide(color: palette.headerWellBorder),
                            ),
                          ),
                          icon: const Icon(Icons.today_rounded, size: 14),
                          label: Text(
                            l10n.homeJumpToCurrentMonth,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: palette.headerOnSurface,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 16),

                  // Hero Total Saved + Savings Rate badge
                  Text(
                    l10n.homeTotalSaved,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: palette.headerOnSurfaceMuted,
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: AmountText(
                          amount: state.monthlyTotalSaved,
                          currency: state.baseCurrency,
                          tone: AmountTone.onHeader,
                          color: isPositiveSavings
                              ? palette.headerOnSurface
                              : palette.headerNegativeText,
                          style: theme.textTheme.headlineLarge?.copyWith(
                            fontSize: 31,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: isPositiveSavings
                              ? palette.headerSavingsPillBg
                              : palette.headerExpensePillBg,
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          l10n.homeSavedRate(savedRateStr),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: isPositiveSavings
                                ? palette.headerSavingsPillText
                                : palette.headerExpensePillText,
                            fontWeight: FontWeight.w700,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Monthly Revenue (tappable to override) & Daily Spending pair
                  Builder(
                    builder: (context) {
                      final largeText =
                          MediaQuery.textScalerOf(context).scale(1.0) > 1.15;

                      final revenueWell = Semantics(
                        button: true,
                        child: Material(
                          color: palette.headerWell,
                          borderRadius: BorderRadius.circular(11),
                          child: InkWell(
                            onTap: onEditRevenue,
                            borderRadius: BorderRadius.circular(11),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(11),
                                border: Border.all(
                                  color: palette.headerWellBorder,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Flexible(
                                        child: Text(
                                          l10n.homeMonthlyRevenue,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: theme.textTheme.labelSmall
                                              ?.copyWith(
                                            color: palette.headerOnSurfaceMuted,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 1.5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: palette.headerBadgeBg,
                                          borderRadius:
                                              BorderRadius.circular(5),
                                        ),
                                        child: Text(
                                          state.isDefaultRevenueForSelectedMonth
                                              ? l10n.homeDefaultBadge
                                              : l10n.homeCustomBadge,
                                          style: theme.textTheme.labelSmall
                                              ?.copyWith(
                                            fontSize: 10,
                                            color: palette.headerOnSurface,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 5),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: AmountText(
                                          amount: state.monthlyRevenue,
                                          currency: state.baseCurrency,
                                          tone: AmountTone.onHeader,
                                          style: theme.textTheme.titleSmall
                                              ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      Icon(
                                        Icons.edit_outlined,
                                        size: 14,
                                        color: palette.headerOnSurfaceMuted,
                                      ),
                                    ],
                                  ),
                                  if (state.monthlyExtraIncome > 0) ...[
                                    const SizedBox(height: 4),
                                    Container(
                                      key: const ValueKey(
                                        'home_extra_income_tag',
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 1.5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: palette.headerSavingsPillBg,
                                        borderRadius: BorderRadius.circular(5),
                                      ),
                                      child: Text(
                                        l10n.homeExtraIncomeTag(
                                          CurrencyFormatter.format(
                                            state.monthlyExtraIncome,
                                            state.baseCurrency,
                                          ),
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                          fontSize: 10.5,
                                          color: palette.headerSavingsPillText,
                                          fontWeight: FontWeight.w700,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      );

                      final spendingWell = Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: palette.headerWell,
                          borderRadius: BorderRadius.circular(11),
                          border: Border.all(color: palette.headerWellBorder),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: Text(
                                    l10n.homeTotalSpending,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: palette.headerOnSurfaceMuted,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  l10n.homeCategoryItemCount(
                                    state.dailyExpensesInSelectedMonth.length,
                                  ),
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    fontSize: 10.5,
                                    color: palette.headerOnSurfaceMuted,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 5),
                            AmountText(
                              amount: state.monthlyDailySpending,
                              currency: state.baseCurrency,
                              tone: AmountTone.onHeader,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      );

                      if (largeText) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            revenueWell,
                            const SizedBox(height: 8),
                            spendingWell,
                          ],
                        );
                      }

                      return IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(child: revenueWell),
                            const SizedBox(width: 10),
                            Expanded(child: spendingWell),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 14),

                  // Signature Move: Live Revenue Allocation Strip (turns red on spending warning)
                  Builder(
                    builder: (context) {
                      final isWarning = state.isSpendingWarningTriggered;
                      String? warningText;
                      if (isWarning && state.spendingWarningValue != null) {
                        if (state.spendingWarningMode ==
                            SpendingWarningMode.percent) {
                          final pctStr = state.spendingWarningValue!
                              .toStringAsFixed(
                                state.spendingWarningValue! % 1 == 0 ? 0 : 1,
                              );
                          warningText = l10n.homeWarningBadgePercent(pctStr);
                        } else if (state.spendingWarningMode ==
                            SpendingWarningMode.amount) {
                          warningText = l10n.homeWarningBadgeAmount(
                            CurrencyFormatter.format(
                              state.spendingWarningValue!,
                              state.baseCurrency,
                            ),
                          );
                        }
                      }

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(
                            width: double.infinity,
                            child: Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 8,
                              runSpacing: 4,
                              children: [
                                Text(
                                  l10n.homeAllocationLabel,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: palette.headerOnSurfaceMuted,
                                  ),
                                ),
                                if (warningText != null)
                                  Container(
                                    key: const ValueKey(
                                      'home_spending_warning_badge',
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: palette.headerExpensePillBg,
                                      borderRadius: BorderRadius.circular(99),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.warning_amber_rounded,
                                          size: 13,
                                          color: palette.headerExpensePillText,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          warningText,
                                          style: theme.textTheme.labelSmall
                                              ?.copyWith(
                                            color:
                                                palette.headerExpensePillText,
                                            fontWeight: FontWeight.w700,
                                            fontFeatures: const [
                                              FontFeature.tabularFigures(),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                else
                                  Text(
                                    '${l10n.homeAllocationSpent(spentPct.toString())} · ${l10n.homeSavedRate(savedRateStr)}',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: palette.headerOnSurfaceMuted,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 6),
                          AllocationStrip(
                            revenue: state.monthlyRevenue,
                            totalSpending: state.monthlyDailySpending,
                            breakdown: breakdown,
                            isWarningTriggered: isWarning,
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SixMonthTrendCard extends StatelessWidget {
  const _SixMonthTrendCard({
    required this.state,
    required this.onSelectMonth,
  });

  final FinanceUiState state;
  final ValueChanged<DateTime> onSelectMonth;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.palette;
    final l10n = context.l10n;
    final localeTag = context.localeTag;
    final points = state.sixMonthTrends;
    final maxValue = points.fold<double>(
      1.0,
      (m, p) {
        final peak = p.revenue > p.spending ? p.revenue : p.spending;
        return peak > m ? peak : m;
      },
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: l10n.homeSixMonthTrendTitle,
          trailingHint: l10n.homeTrendTapHint,
        ),
        const SizedBox(height: 10),
        Card(
          key: const ValueKey('home_six_month_trend_card'),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    _TrendLegendDot(
                      color: palette.savings,
                      label: l10n.homeTrendRevenueLegend,
                    ),
                    const SizedBox(width: 14),
                    _TrendLegendDot(
                      color: theme.colorScheme.primary,
                      label: l10n.homeTrendSpendingLegend,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 122,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (final point in points)
                        Expanded(
                          child: Builder(
                            builder: (context) {
                              final isSelected =
                                  point.yearMonth == state.selectedMonthKey;
                              final revFrac =
                                  (point.revenue / maxValue).clamp(0.0, 1.0);
                              final spentFrac =
                                  (point.spending / maxValue).clamp(0.0, 1.0);
                              final isOverspent = point.spending > point.revenue &&
                                  point.revenue > 0;
                              final shortMonth = DateFormat.MMM(localeTag)
                                  .format(point.monthDate);
                              final rateText = point.revenue > 0
                                  ? '${point.savingsRate.round()}%'
                                  : '—';

                              return InkWell(
                                key: ValueKey(
                                  'trend_month_${point.yearMonth}',
                                ),
                                onTap: () => onSelectMonth(point.monthDate),
                                borderRadius: BorderRadius.circular(8),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 4,
                                    horizontal: 2,
                                  ),
                                  decoration: isSelected
                                      ? BoxDecoration(
                                          color: theme
                                              .colorScheme.primaryContainer
                                              .withValues(alpha: 0.55),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        )
                                      : null,
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      Text(
                                        rateText,
                                        maxLines: 1,
                                        style:
                                            theme.textTheme.labelSmall?.copyWith(
                                          fontSize: 10,
                                          color: isOverspent
                                              ? palette.expense
                                              : palette.inkMuted,
                                          fontWeight: isSelected
                                              ? FontWeight.w800
                                              : FontWeight.w600,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Expanded(
                                        child: Align(
                                          alignment: Alignment.bottomCenter,
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.end,
                                            children: [
                                              Container(
                                                width: 10,
                                                height: (68 * revFrac)
                                                    .clamp(3.0, 68.0),
                                                decoration: BoxDecoration(
                                                  color: palette.savings
                                                      .withValues(
                                                    alpha: isSelected
                                                        ? 0.95
                                                        : 0.55,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(3),
                                                ),
                                              ),
                                              const SizedBox(width: 3),
                                              Container(
                                                width: 10,
                                                height: (68 * spentFrac)
                                                    .clamp(3.0, 68.0),
                                                decoration: BoxDecoration(
                                                  color: (isOverspent
                                                          ? palette.expense
                                                          : theme.colorScheme
                                                              .primary)
                                                      .withValues(
                                                    alpha: isSelected
                                                        ? 1.0
                                                        : 0.65,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(3),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 5),
                                      Text(
                                        shortMonth,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style:
                                            theme.textTheme.labelSmall?.copyWith(
                                          fontSize: 10.5,
                                          color: isSelected
                                              ? theme.colorScheme.primary
                                              : palette.inkMuted,
                                          fontWeight: isSelected
                                              ? FontWeight.w800
                                              : FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _TrendLegendDot extends StatelessWidget {
  const _TrendLegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.palette;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: palette.inkMuted,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _CategoryLedgerRow extends StatelessWidget {
  const _CategoryLedgerRow({
    required this.entry,
    required this.baseCurrency,
    required this.onTap,
  });

  final CategoryBreakdownEntry entry;
  final String baseCurrency;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.palette;
    final l10n = context.l10n;
    final cat = entry.category;
    final pct = entry.percentage.round();
    final fraction = (entry.percentage / 100).clamp(0.02, 1.0);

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
                color: cat.color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                cat.icon,
                size: 19,
                color: categoryIconInk(cat.color, theme.brightness),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          localizedCategoryName(cat, l10n),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      AmountText(
                        amount: entry.totalAmount,
                        currency: baseCurrency,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(3),
                          child: Container(
                            height: 5,
                            color: palette.ledgerWell,
                            alignment: Alignment.centerLeft,
                            child: FractionallySizedBox(
                              widthFactor: fraction,
                              child: Container(
                                height: 5,
                                decoration: BoxDecoration(
                                  color: cat.color,
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '${l10n.homeCategoryItemCount(entry.expenseCount)} · $pct%',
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
            const SizedBox(width: 6),
            Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: palette.inkMuted,
            ),
          ],
        ),
      ),
    );
  }
}

class _DailyExpenseRow extends StatelessWidget {
  const _DailyExpenseRow({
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
    final dateText = CurrencyFormatter.formatShortDate(
      expense.date,
      locale: context.localeTag,
    );

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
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
                  const SizedBox(height: 2),
                  Text(
                    '${localizedCategoryName(category, l10n)} · ${localizedPaymentMethodName(method, l10n)} · $dateText',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: palette.inkMuted,
                    ),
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

/// Interactive Category Detail Drill-Down sheet showing every daily expense recorded
/// under the tapped category for the selected month.
class _CategoryDrillDownSheet extends ConsumerWidget {
  const _CategoryDrillDownSheet({required this.categoryId});

  final String categoryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(financeUiProvider);
    final theme = Theme.of(context);
    final palette = context.palette;
    final l10n = context.l10n;

    final category = state.categoryById(categoryId);
    final items = state.dailyExpensesForCategoryInMonth(categoryId);
    final total = items.fold(0.0, (sum, e) => sum + e.baseAmount);
    final monthText = CurrencyFormatter.formatMonth(
      state.selectedMonth,
      locale: context.localeTag,
    );

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.62,
      minChildSize: 0.4,
      maxChildSize: 0.92,
      builder: (context, scrollController) {
        return Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: palette.hairline,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 12, 12),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: (category?.color ?? palette.inkMuted)
                          .withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(
                      category?.icon ?? Icons.category_outlined,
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
                          localizedCategoryName(category, l10n),
                          style: theme.textTheme.titleMedium,
                        ),
                        Text(
                          l10n.homeCategoryDetailSubtitle(
                            monthText,
                            items.length,
                          ),
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  AmountText(
                    amount: total,
                    currency: state.baseCurrency,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: 4),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                    tooltip: l10n.commonClose,
                  ),
                ],
              ),
            ),
            const Divider(),
            Expanded(
              child: items.isEmpty
                  ? EmptyStateView(
                      icon: Icons.receipt_long_outlined,
                      title: l10n.homeNoCategorySpendingTitle,
                      subtitle: l10n.homeNoCategorySpendingSubtitle,
                    )
                  : ListView.separated(
                      controller: scrollController,
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                      itemCount: items.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final tx = items[index];
                        final method =
                            state.paymentMethodById(tx.paymentMethodId);
                        final dateStr = CurrencyFormatter.formatShortDate(
                          tx.date,
                          locale: context.localeTag,
                        );
                        return Card(
                          child: ListTile(
                            onTap: () {
                              final router = GoRouter.of(context);
                              Navigator.of(context).pop();
                              router.push('/transactions/${tx.id}');
                            },
                            title: Text(
                              localizedExpenseTitle(tx, l10n),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              '${localizedPaymentMethodName(method, l10n)} · $dateStr',
                              style: theme.textTheme.bodySmall,
                            ),
                            trailing: AmountText(
                              amount: -tx.amount,
                              currency: tx.currency,
                              tone: AmountTone.expense,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _EditMonthlyRevenueSheet extends ConsumerStatefulWidget {
  const _EditMonthlyRevenueSheet({
    required this.monthKey,
    required this.monthDate,
    required this.baseCurrency,
    required this.currentRevenue,
    required this.defaultRevenue,
    required this.isDefault,
    required this.initialNote,
  });

  final String monthKey;
  final DateTime monthDate;
  final String baseCurrency;
  final double currentRevenue;
  final double defaultRevenue;
  final bool isDefault;
  final String initialNote;

  @override
  ConsumerState<_EditMonthlyRevenueSheet> createState() =>
      _EditMonthlyRevenueSheetState();
}

class _EditMonthlyRevenueSheetState
    extends ConsumerState<_EditMonthlyRevenueSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(
      text: widget.currentRevenue.toStringAsFixed(2),
    );
    _noteController = TextEditingController(text: widget.initialNote);
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_submitting || !_formKey.currentState!.validate()) return;
    final l10n = context.l10n;
    final amount = double.parse(_amountController.text.trim());

    setState(() => _submitting = true);
    try {
      await ref.read(financeUiProvider.notifier).setMonthlyRevenueOverride(
            widget.monthKey,
            amount,
            note: _noteController.text,
          );
      if (!mounted) return;
      AppAlert.success(context, l10n.revenueUpdatedSnack);
      Navigator.of(context).pop();
    } on ApiException catch (e) {
      if (!mounted) return;
      AppAlert.error(context, e.message);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _resetToDefault() async {
    if (_submitting) return;
    final l10n = context.l10n;

    setState(() => _submitting = true);
    try {
      await ref
          .read(financeUiProvider.notifier)
          .clearMonthlyRevenueOverride(widget.monthKey);
      if (!mounted) return;
      AppAlert.success(context, l10n.revenueRevertedSnack);
      Navigator.of(context).pop();
    } on ApiException catch (e) {
      if (!mounted) return;
      AppAlert.error(context, e.message);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  DateTime _defaultIncomeDateForMonth() {
    final now = DateTime.now();
    if (widget.monthDate.year == now.year &&
        widget.monthDate.month == now.month) {
      return DateTime(now.year, now.month, now.day);
    }
    return DateTime(widget.monthDate.year, widget.monthDate.month, 1);
  }

  @override
  Widget build(BuildContext context) {
    final liveState = ref.watch(financeUiProvider);
    final theme = Theme.of(context);
    final palette = context.palette;
    final l10n = context.l10n;
    final localeTag = context.localeTag;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final monthLabel = CurrencyFormatter.formatMonth(
      widget.monthDate,
      locale: localeTag,
    );

    final monthIncomes = liveState.incomes
        .where((i) => FinanceUiState.yearMonthKey(i.date) == widget.monthKey)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    final extraTotal = monthIncomes.fold(0.0, (s, i) => s + i.baseAmount);
    final parsedBase =
        double.tryParse(_amountController.text.trim()) ?? widget.currentRevenue;
    final combinedTotal = (parsedBase < 0 ? 0.0 : parsedBase) + extraTotal;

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
                      l10n.revenueEditMonthTitle(monthLabel),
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
              if (extraTotal > 0) ...[
                const SizedBox(height: 10),
                Container(
                  key: const ValueKey('revenue_total_summary_banner'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: palette.savingsSoft,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.account_balance_wallet_outlined,
                        size: 17,
                        color: palette.savings,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.revenueTotalSummary(
                            CurrencyFormatter.format(
                              combinedTotal,
                              widget.baseCurrency,
                            ),
                          ),
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: palette.savings,
                            fontWeight: FontWeight.w800,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 14),
              Text(
                l10n.revenueBaseSectionTitle,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: palette.inkMuted,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                key: const ValueKey('revenue_base_amount_field'),
                controller: _amountController,
                onChanged: (_) => setState(() {}),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
                decoration: InputDecoration(
                  labelText: l10n.revenueAmountLabel(widget.baseCurrency),
                ),
                validator: (v) {
                  final parsed = double.tryParse((v ?? '').trim());
                  if (parsed == null || parsed < 0) {
                    return l10n.validationNonNegativeAmount;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _noteController,
                decoration: InputDecoration(
                  labelText: l10n.revenueNoteLabel,
                  hintText: l10n.revenueNoteHint,
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _submitting ? null : _save,
                child: _submitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.commonSave),
              ),
              if (!widget.isDefault) ...[
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: _submitting ? null : _resetToDefault,
                  child: Text(
                    l10n.revenueResetToDefault(
                      CurrencyFormatter.format(
                        widget.defaultRevenue,
                        widget.baseCurrency,
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 18),
              const Divider(),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.revenueExtraIncomesSection(monthIncomes.length),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    key: const ValueKey('revenue_sheet_add_income_btn'),
                    onPressed: () => showIncomeEditorSheet(
                      context,
                      initialDate: _defaultIncomeDateForMonth(),
                    ),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: Text(l10n.incomeAddTitle),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              if (monthIncomes.isEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: palette.ledgerWell,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    l10n.revenueExtraIncomesEmpty,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: palette.inkMuted,
                    ),
                  ),
                )
              else
                Card(
                  margin: EdgeInsets.zero,
                  child: Column(
                    children: [
                      for (var i = 0; i < monthIncomes.length; i++) ...[
                        InkWell(
                          onTap: () => showIncomeEditorSheet(
                            context,
                            existingIncome: monthIncomes[i],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 34,
                                  height: 34,
                                  decoration: BoxDecoration(
                                    color: palette.savingsSoft,
                                    borderRadius: BorderRadius.circular(9),
                                  ),
                                  child: Icon(
                                    Icons.trending_up_rounded,
                                    size: 18,
                                    color: palette.savings,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        monthIncomes[i].title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        [
                                          if (monthIncomes[i]
                                              .source
                                              .trim()
                                              .isNotEmpty)
                                            monthIncomes[i].source.trim(),
                                          CurrencyFormatter.formatShortDate(
                                            monthIncomes[i].date,
                                            locale: localeTag,
                                          ),
                                        ].join(' · '),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                          color: palette.inkMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    AmountText(
                                      amount: monthIncomes[i].amount,
                                      currency: monthIncomes[i].currency,
                                      tone: AmountTone.savings,
                                      showSign: true,
                                      style:
                                          theme.textTheme.bodyMedium?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    if (monthIncomes[i].currency !=
                                        widget.baseCurrency)
                                      Text(
                                        '≈ ${CurrencyFormatter.format(monthIncomes[i].baseAmount, widget.baseCurrency)}',
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                          color: palette.inkMuted,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (i < monthIncomes.length - 1)
                          const Divider(height: 1, indent: 56),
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
}

/// Interactive Month & Year Picker bottom sheet for jumping directly to any
/// month or back to the current month in a single tap.
class _MonthYearPickerSheet extends StatefulWidget {
  const _MonthYearPickerSheet({required this.initialMonth});

  final DateTime initialMonth;

  @override
  State<_MonthYearPickerSheet> createState() => _MonthYearPickerSheetState();
}

class _MonthYearPickerSheetState extends State<_MonthYearPickerSheet> {
  late int _displayYear;

  @override
  void initState() {
    super.initState();
    _displayYear = widget.initialMonth.year;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.palette;
    final l10n = context.l10n;
    final localeTag = context.localeTag;
    final now = DateTime.now();
    final isCurrentSelected = widget.initialMonth.year == now.year &&
        widget.initialMonth.month == now.month;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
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
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.homePickMonthTitle,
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
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: () => setState(() => _displayYear -= 1),
                icon: const Icon(Icons.chevron_left_rounded),
                tooltip: '${_displayYear - 1}',
              ),
              Text(
                '$_displayYear',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              IconButton(
                onPressed: () => setState(() => _displayYear += 1),
                icon: const Icon(Icons.chevron_right_rounded),
                tooltip: '${_displayYear + 1}',
              ),
            ],
          ),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 2.35,
            ),
            itemCount: 12,
            itemBuilder: (context, index) {
              final month = index + 1;
              final monthDate = DateTime(_displayYear, month, 1);
              final label = DateFormat.MMM(localeTag).format(monthDate);
              final isSelected = _displayYear == widget.initialMonth.year &&
                  month == widget.initialMonth.month;
              final isCurrent =
                  _displayYear == now.year && month == now.month;

              return Material(
                color: isSelected
                    ? theme.colorScheme.primary
                    : (isCurrent
                        ? theme.colorScheme.primaryContainer
                        : palette.ledgerWell),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: BorderSide(
                    color: isSelected
                        ? theme.colorScheme.primary
                        : (isCurrent
                            ? theme.colorScheme.primary.withValues(alpha: 0.45)
                            : palette.hairline),
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => Navigator.of(context).pop(monthDate),
                  child: Center(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: isSelected
                            ? Colors.white
                            : (isCurrent
                                ? theme.colorScheme.onPrimaryContainer
                                : palette.inkPrimary),
                        fontWeight: (isSelected || isCurrent)
                            ? FontWeight.w800
                            : FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          if (!isCurrentSelected) ...[
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: () => Navigator.of(context).pop(
                DateTime(now.year, now.month, 1),
              ),
              icon: const Icon(Icons.today_rounded, size: 18),
              label: Text(l10n.homeBackToCurrentMonth),
            ),
          ],
        ],
      ),
    );
  }
}
