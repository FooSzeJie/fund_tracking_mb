import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/l10n_extensions.dart';
import '../../../../core/state/finance_ui_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/amount_text.dart';
import '../../../../core/widgets/budget_progress_bar.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../transactions/presentation/widgets/quick_add_transaction_sheet.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(financeUiProvider);
    final notifier = ref.read(financeUiProvider.notifier);
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final recentTx = state.transactions.take(5).toList();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.homeGreeting(state.userName),
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              l10n.homeSubtitle,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isTablet = constraints.maxWidth >= 768;
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1000),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                children: [
                  // Monthly Review Hero Card
                  _MonthlyReviewCard(
                    state: state,
                    onPrevMonth: () => notifier.shiftMonth(-1),
                    onNextMonth: () => notifier.shiftMonth(1),
                    onToggleGroupScope: notifier.toggleIncludeGroupInMonthlyReview,
                  ),
                  const SizedBox(height: 22),

                  // Active Travel & Event Groups
                  SectionHeader(
                    title: l10n.homeActiveGroupsSection,
                    actionLabel: l10n.homeAllGroups,
                    onAction: () => context.go('/groups'),
                  ),
                  const SizedBox(height: 10),
                  if (state.groups.isEmpty)
                    Card(
                      child: EmptyStateView(
                        icon: Icons.luggage_outlined,
                        title: l10n.homeNoGroupsTitle,
                        subtitle: l10n.homeNoGroupsSubtitle,
                        actionLabel: l10n.homeGoToGroups,
                        onAction: () => context.go('/groups'),
                      ),
                    )
                  else
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: isTablet ? 2 : 1,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        mainAxisExtent: 132,
                      ),
                      itemCount: state.groups.length,
                      itemBuilder: (context, index) {
                        final group = state.groups[index];
                        final spent = state.spentForGroup(group);
                        final remaining = group.budgetAmount - spent;
                        final isOver = remaining < 0;

                        return Card(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () => context.push('/groups/${group.id}'),
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          group.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: theme.textTheme.titleSmall
                                              ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      _ModePill(
                                        label: group.mode == GroupMode.shared
                                            ? l10n.commonShared
                                            : l10n.commonPersonal,
                                      ),
                                    ],
                                  ),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              isOver
                                                  ? l10n.homeOverBudget
                                                  : l10n.homeRemaining,
                                              style: theme.textTheme.labelSmall
                                                  ?.copyWith(
                                                color: isOver
                                                    ? theme.colorScheme.error
                                                    : theme.colorScheme
                                                        .onSurfaceVariant,
                                              ),
                                            ),
                                            AmountText(
                                              amount: remaining,
                                              currency: group.currency,
                                              tone: isOver
                                                  ? AmountTone.expense
                                                  : AmountTone.neutral,
                                              style: theme
                                                  .textTheme.titleMedium
                                                  ?.copyWith(
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Text(
                                        l10n.homeOfBudget(
                                          CurrencyFormatter.format(
                                            group.budgetAmount,
                                            group.currency,
                                          ),
                                        ),
                                        style:
                                            theme.textTheme.bodySmall?.copyWith(
                                          color: theme
                                              .colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                  BudgetProgressBar(
                                    spent: spent,
                                    budget: group.budgetAmount,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  const SizedBox(height: 22),

                  // Recent Transactions
                  SectionHeader(
                    title: l10n.homeRecentActivity,
                    actionLabel: l10n.homeSeeAll,
                    onAction: () => context.go('/transactions'),
                  ),
                  const SizedBox(height: 10),
                  if (recentTx.isEmpty)
                    Card(
                      child: EmptyStateView(
                        icon: Icons.receipt_long_outlined,
                        title: l10n.homeNoTxTitle,
                        subtitle: l10n.homeNoTxSubtitle,
                        actionLabel: l10n.homeAddTransaction,
                        onAction: () => showQuickAddTransactionSheet(context),
                      ),
                    )
                  else
                    Card(
                      child: Column(
                        children: [
                          for (var i = 0; i < recentTx.length; i++) ...[
                            _RecentTxRow(
                              tx: recentTx[i],
                              state: state,
                            ),
                            if (i < recentTx.length - 1) const Divider(),
                          ],
                        ],
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _MonthlyReviewCard extends StatelessWidget {
  const _MonthlyReviewCard({
    required this.state,
    required this.onPrevMonth,
    required this.onNextMonth,
    required this.onToggleGroupScope,
  });

  final FinanceUiState state;
  final VoidCallback onPrevMonth;
  final VoidCallback onNextMonth;
  final ValueChanged<bool> onToggleGroupScope;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final localeTag = context.localeTag;
    final isPositiveSavings = state.monthlyNetSavings >= 0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Month navigation row
            Row(
              children: [
                IconButton(
                  onPressed: onPrevMonth,
                  icon: const Icon(Icons.chevron_left_rounded),
                  visualDensity: VisualDensity.compact,
                  tooltip: l10n.homePrevMonth,
                ),
                Expanded(
                  child: Text(
                    CurrencyFormatter.formatMonth(
                      state.selectedMonth,
                      locale: localeTag,
                    ),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: onNextMonth,
                  icon: const Icon(Icons.chevron_right_rounded),
                  visualDensity: VisualDensity.compact,
                  tooltip: l10n.homeNextMonth,
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Net Savings headline & Savings Rate badge
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.homeNetSavings,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 4),
                      AmountText(
                        amount: state.monthlyNetSavings,
                        currency: state.baseCurrency,
                        showSign: true,
                        tone: isPositiveSavings
                            ? AmountTone.income
                            : AmountTone.expense,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.6,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: (isPositiveSavings
                            ? AppColors.income
                            : theme.colorScheme.error)
                        .withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    l10n.homeSavedRate(
                      state.monthlySavingsRate.toStringAsFixed(0),
                    ),
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: isPositiveSavings
                          ? AppColors.income
                          : theme.colorScheme.error,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Revenue vs Spending split
            Row(
              children: [
                Expanded(
                  child: _MiniMetricBox(
                    label: l10n.homeRevenue,
                    amount: state.monthlyRevenue,
                    currency: state.baseCurrency,
                    tone: AmountTone.income,
                    icon: Icons.south_west_rounded,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _MiniMetricBox(
                    label: l10n.homeSpending,
                    amount: state.monthlySpending,
                    currency: state.baseCurrency,
                    tone: AmountTone.expense,
                    icon: Icons.north_east_rounded,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            const Divider(),
            const SizedBox(height: 8),

            // Daily-only vs Daily + Groups toggle
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.homeIncludeGroupSpending,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Switch.adaptive(
                  value: state.includeGroupInMonthlyReview,
                  onChanged: onToggleGroupScope,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniMetricBox extends StatelessWidget {
  const _MiniMetricBox({
    required this.label,
    required this.amount,
    required this.currency,
    required this.tone,
    required this.icon,
  });

  final String label;
  final double amount;
  final String currency;
  final AmountTone tone;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent =
        tone == AmountTone.income ? AppColors.income : theme.colorScheme.error;

    return Container(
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
              Icon(icon, size: 14, color: accent),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          AmountText(
            amount: amount,
            currency: currency,
            tone: AmountTone.neutral,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _ModePill extends StatelessWidget {
  const _ModePill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _RecentTxRow extends StatelessWidget {
  const _RecentTxRow({required this.tx, required this.state});

  final FinanceTransaction tx;
  final FinanceUiState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final localeTag = context.localeTag;
    final category = state.categoryById(tx.categoryId);
    final group = tx.groupId != null ? state.groupById(tx.groupId!) : null;
    final tone = switch (tx.type) {
      TransactionType.income => AmountTone.income,
      TransactionType.expense => AmountTone.expense,
    };
    final signedAmount =
        tx.type == TransactionType.expense ? -tx.amount : tx.amount;
    final formattedDate =
        CurrencyFormatter.formatShortDate(tx.date, locale: localeTag);

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          category?.icon ?? Icons.receipt_outlined,
          size: 20,
          color: theme.colorScheme.onSurface,
        ),
      ),
      title: Text(
        tx.note,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        group != null
            ? '${group.name} · $formattedDate'
            : '${localizedCategoryName(category, l10n)} · $formattedDate',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          AmountText(
            amount: signedAmount,
            currency: tx.currency,
            showSign: true,
            tone: tone,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          if (tx.currency != state.baseCurrency)
            Text(
              '≈ ${CurrencyFormatter.format(tx.baseAmount, state.baseCurrency)}',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}
