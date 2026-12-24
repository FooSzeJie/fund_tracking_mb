import 'package:flutter_riverpod/flutter_riverpod.dart';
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

class GroupDetailScreen extends ConsumerWidget {
  const GroupDetailScreen({super.key, required this.groupId});

  final String groupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(financeUiProvider);
    final group = state.groupById(groupId);
    final theme = Theme.of(context);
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
    final remaining = group.budgetAmount - spent;
    final isOver = remaining < 0;
    final groupTxs = state.transactions
        .where((tx) => tx.groupId == group.id)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    return Scaffold(
      appBar: AppBar(
        title: Text(group.name),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  group.mode == GroupMode.shared
                      ? l10n.commonShared
                      : l10n.commonPersonal,
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showQuickAddTransactionSheet(
          context,
          presetGroupId: group.id,
        ),
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.groupDetailAddExpense),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
            children: [
              // Live Group Balance Card (Starting Money - Total Spent = Remaining)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (group.description.isNotEmpty) ...[
                        Text(
                          group.description,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isOver
                                      ? l10n.groupDetailOverBudgetBy
                                      : l10n.groupsRemainingMoney,
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: isOver
                                        ? theme.colorScheme.error
                                        : theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                AmountText(
                                  amount: remaining,
                                  currency: group.currency,
                                  tone: isOver
                                      ? AmountTone.expense
                                      : AmountTone.neutral,
                                  style:
                                      theme.textTheme.headlineMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (isOver)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.error
                                    .withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                l10n.homeOverBudget,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.error,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      BudgetProgressBar(
                        spent: spent,
                        budget: group.budgetAmount,
                        height: 10,
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: _GroupStat(
                              label: l10n.groupDetailStartingMoney,
                              value: CurrencyFormatter.format(
                                group.budgetAmount,
                                group.currency,
                              ),
                            ),
                          ),
                          Expanded(
                            child: _GroupStat(
                              label: l10n.groupDetailTotalSpent,
                              value: CurrencyFormatter.format(
                                spent,
                                group.currency,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Shared group member split summary
              if (group.mode == GroupMode.shared &&
                  group.members.isNotEmpty) ...[
                const SizedBox(height: 22),
                SectionHeader(title: l10n.groupDetailSplitSummary),
                const SizedBox(height: 10),
                Card(
                  child: Column(
                    children: [
                      for (var i = 0; i < group.members.length; i++) ...[
                        Builder(
                          builder: (context) {
                            final m = group.members[i];
                            final isOwed = m.netBalance >= 0;
                            return ListTile(
                              leading: CircleAvatar(
                                backgroundColor:
                                    theme.colorScheme.surfaceContainerHighest,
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
                              trailing: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    isOwed
                                        ? l10n.groupDetailGetsBack
                                        : l10n.groupDetailOwes,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: isOwed
                                          ? AppColors.income
                                          : theme.colorScheme.error,
                                    ),
                                  ),
                                  AmountText(
                                    amount: m.netBalance.abs(),
                                    currency: group.currency,
                                    tone: isOwed
                                        ? AmountTone.income
                                        : AmountTone.expense,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                        if (i < group.members.length - 1) const Divider(),
                      ],
                    ],
                  ),
                ),
              ],

              // Group Expenses list
              const SizedBox(height: 22),
              SectionHeader(title: l10n.groupDetailExpensesCount(groupTxs.length)),
              const SizedBox(height: 10),
              if (groupTxs.isEmpty)
                Card(
                  child: EmptyStateView(
                    icon: Icons.receipt_outlined,
                    title: l10n.groupDetailNoExpensesTitle,
                    subtitle: l10n.groupDetailNoExpensesSubtitle,
                    actionLabel: l10n.groupDetailAddExpense,
                    onAction: () => showQuickAddTransactionSheet(
                      context,
                      presetGroupId: group.id,
                    ),
                  ),
                )
              else
                Card(
                  child: Column(
                    children: [
                      for (var i = 0; i < groupTxs.length; i++) ...[
                        Builder(
                          builder: (context) {
                            final tx = groupTxs[i];
                            final cat = state.categoryById(tx.categoryId);
                            final catLabel = localizedCategoryName(
                              cat,
                              l10n,
                              fallback: l10n.txTypeExpense,
                            );
                            final dateLabel = CurrencyFormatter.formatShortDate(
                              tx.date,
                              locale: localeTag,
                            );
                            return ListTile(
                              leading: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color:
                                      theme.colorScheme.surfaceContainerHighest,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  cat?.icon ?? Icons.receipt_outlined,
                                  size: 20,
                                ),
                              ),
                              title: Text(
                                tx.note,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Text('$catLabel · $dateLabel'),
                              trailing: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  AmountText(
                                    amount: -tx.amount,
                                    currency: tx.currency,
                                    tone: AmountTone.expense,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  if (tx.currency != state.baseCurrency)
                                    Text(
                                      '≈ ${CurrencyFormatter.format(tx.baseAmount, state.baseCurrency)}',
                                      style:
                                          theme.textTheme.labelSmall?.copyWith(
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                ],
                              ),
                            );
                          },
                        ),
                        if (i < groupTxs.length - 1) const Divider(),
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

class _GroupStat extends StatelessWidget {
  const _GroupStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
