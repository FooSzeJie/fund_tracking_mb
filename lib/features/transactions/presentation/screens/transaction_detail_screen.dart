import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/l10n_extensions.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/state/finance_ui_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/amount_text.dart';
import '../../../../core/widgets/app_alert.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../widgets/quick_add_transaction_sheet.dart';

/// Read-only Expense Detail screen for both Daily Spending and Travel Group items.
/// Keeps viewing separated from editing, with explicit Edit and Delete actions inside.
class TransactionDetailScreen extends ConsumerWidget {
  const TransactionDetailScreen({super.key, required this.expenseId});

  final String expenseId;

  Future<void> _confirmAndDelete(
    BuildContext context,
    WidgetRef ref,
    ExpenseItem expense,
    VoidCallback onDeleted,
  ) async {
    final l10n = context.l10n;
    final palette = context.palette;

    final confirmed = await showDialog<bool>(
      context: context,
      useRootNavigator: true,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.deleteExpenseConfirmTitle),
        content: Text(l10n.deleteExpenseConfirmBody),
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

    if (confirmed != true || !context.mounted) return;

    try {
      await ref.read(financeUiProvider.notifier).deleteExpense(expense.id);
      if (!context.mounted) return;
      AppAlert.success(context, l10n.txDeletedSnack);
      onDeleted();
    } on ApiException catch (e) {
      if (!context.mounted) return;
      AppAlert.error(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(financeUiProvider);
    final expense = state.expenseById(expenseId);
    final theme = Theme.of(context);
    final palette = context.palette;
    final l10n = context.l10n;
    final localeTag = context.localeTag;

    if (expense == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.txDetailTitle)),
        body: EmptyStateView(
          icon: Icons.receipt_long_outlined,
          title: l10n.txDetailNotFoundTitle,
          subtitle: l10n.txDetailNotFoundSubtitle,
        ),
      );
    }

    final category = state.categoryById(expense.categoryId);
    final method = state.paymentMethodById(expense.paymentMethodId);
    final linkedGroup =
        expense.scope == ExpenseScope.group && expense.groupId != null
            ? state.groupById(expense.groupId!)
            : null;
    final isGroupScope = expense.scope == ExpenseScope.group;
    final isForeign = expense.currency != state.baseCurrency;
    final isDark = theme.brightness == Brightness.dark;
    final titleText = localizedExpenseTitle(expense, l10n);
    final noteText = localizedExpenseNote(expense);
    final dateText = CurrencyFormatter.formatShortDate(
      expense.date,
      locale: localeTag,
    );

    void leaveAfterDelete() {
      if (!context.mounted) return;
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(isGroupScope ? '/groups' : '/transactions');
      }
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: CustomScrollView(
          slivers: [
            // Adaptive Indigo Mist (Light) / Twilight Sumi-Indigo (Dark) Statement Header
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
                        padding: const EdgeInsets.fromLTRB(8, 6, 16, 22),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Top Navigation Row
                            Row(
                              children: [
                                BackButton(color: palette.headerOnSurface),
                                Expanded(
                                  child: Semantics(
                                    header: true,
                                    child: Text(
                                      l10n.txDetailTitle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style:
                                          theme.textTheme.titleLarge?.copyWith(
                                        color: palette.headerOnSurface,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isGroupScope
                                        ? palette.headerTravelPillBg
                                        : palette.headerWell,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: isGroupScope
                                          ? palette.headerTravelPillText
                                              .withValues(alpha: 0.25)
                                          : palette.headerWellBorder,
                                    ),
                                  ),
                                  child: Text(
                                    isGroupScope
                                        ? l10n.scopeTravelGroup
                                        : l10n.scopeDailyUse,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: isGroupScope
                                          ? palette.headerTravelPillText
                                          : palette.headerOnSurface,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            // Hero Category Icon, Note & Tabular Outflow Amount
                            Padding(
                              padding: const EdgeInsets.fromLTRB(10, 14, 2, 0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Container(
                                        width: 44,
                                        height: 44,
                                        decoration: BoxDecoration(
                                          color: palette.headerWell,
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          border: Border.all(
                                            color: palette.headerWellBorder,
                                          ),
                                        ),
                                        child: Icon(
                                          category?.icon ??
                                              Icons.receipt_outlined,
                                          size: 22,
                                          color: category != null
                                              ? categoryIconInk(
                                                  category.color,
                                                  theme.brightness,
                                                )
                                              : palette.headerOnSurface,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              titleText,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: theme
                                                  .textTheme.titleMedium
                                                  ?.copyWith(
                                                color: palette.headerOnSurface,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              '${localizedCategoryName(category, l10n)} · $dateText',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: theme.textTheme.bodySmall
                                                  ?.copyWith(
                                                color: palette
                                                    .headerOnSurfaceMuted,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  AmountText(
                                    amount: -expense.amount,
                                    currency: expense.currency,
                                    tone: AmountTone.onHeader,
                                    color: palette.headerOnSurface,
                                    style: theme.textTheme.headlineLarge
                                        ?.copyWith(fontSize: 32),
                                  ),
                                  if (isForeign) ...[
                                    const SizedBox(height: 12),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 10,
                                      ),
                                      decoration: BoxDecoration(
                                        color: palette.headerFxWellBg,
                                        borderRadius: BorderRadius.circular(11),
                                        border: Border.all(
                                          color: palette.headerFxWellBorder,
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.currency_exchange_rounded,
                                            size: 16,
                                            color: palette.headerFxWellText,
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              l10n.quickAddFxPreview,
                                              style: theme.textTheme.labelMedium
                                                  ?.copyWith(
                                                color: palette.headerFxWellText,
                                              ),
                                            ),
                                          ),
                                          AmountText(
                                            amount: expense.baseAmount,
                                            currency: state.baseCurrency,
                                            tone: AmountTone.onHeader,
                                            color: palette.headerFxWellText,
                                            style: theme.textTheme.titleSmall
                                                ?.copyWith(
                                              fontWeight: FontWeight.w800,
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

            // Ledger Details Card + Edit & Delete Actions
            SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 960),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 18, 16, 36),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Card(
                          child: Column(
                            children: [
                              _DetailRow(
                                icon: isGroupScope
                                    ? Icons.luggage_outlined
                                    : Icons.today_outlined,
                                iconColor: isGroupScope
                                    ? palette.travel
                                    : theme.colorScheme.primary,
                                label: l10n.txDetailScopeLabel,
                                value: isGroupScope
                                    ? (linkedGroup?.name ??
                                        l10n.scopeTravelGroup)
                                    : l10n.scopeDailyUse,
                                onTap: linkedGroup != null
                                    ? () =>
                                        context.push('/groups/${linkedGroup.id}')
                                    : null,
                              ),
                              if (linkedGroup != null &&
                                  linkedGroup.mode == GroupMode.shared) ...[
                                const Divider(indent: 52),
                                _DetailRow(
                                  icon: expense.splitMode ==
                                          ExpenseSplitMode.self
                                      ? Icons.person_outline_rounded
                                      : Icons.groups_outlined,
                                  iconColor: expense.splitMode ==
                                          ExpenseSplitMode.self
                                      ? theme.colorScheme.primary
                                      : palette.travel,
                                  label: l10n.txDetailPaymentTypeLabel,
                                  value: expense.splitMode ==
                                          ExpenseSplitMode.self
                                      ? l10n.splitModeSelfPay
                                      : l10n.splitModeSharePay,
                                ),
                                if (expense.paidByDisplayName.isNotEmpty) ...[
                                  const Divider(indent: 52),
                                  _DetailRow(
                                    icon: Icons.badge_outlined,
                                    iconColor: palette.inkPrimary,
                                    label: l10n.txDetailPaidByLabel,
                                    value: expense.paidByDisplayName,
                                  ),
                                ],
                              ],
                              const Divider(indent: 52),
                              _DetailRow(
                                icon: category?.icon ?? Icons.category_outlined,
                                iconColor: category != null
                                    ? categoryIconInk(
                                        category.color,
                                        theme.brightness,
                                      )
                                    : palette.inkMuted,
                                label: l10n.commonCategory,
                                value: localizedCategoryName(category, l10n),
                              ),
                              const Divider(indent: 52),
                              _DetailRow(
                                icon: method?.icon ?? Icons.credit_card_outlined,
                                iconColor: palette.inkPrimary,
                                label: l10n.commonPaymentMethod,
                                value: localizedPaymentMethodName(method, l10n),
                              ),
                              const Divider(indent: 52),
                              _DetailRow(
                                icon: Icons.calendar_today_outlined,
                                iconColor: palette.inkPrimary,
                                label: l10n.txDetailDateLabel,
                                value: dateText,
                              ),
                              const Divider(indent: 52),
                              _DetailRow(
                                icon: Icons.payments_outlined,
                                iconColor: palette.inkPrimary,
                                label: l10n.commonCurrency,
                                value: expense.currency,
                                tabular: true,
                              ),
                              if (isForeign) ...[
                                const Divider(indent: 52),
                                _DetailRow(
                                  icon: Icons.lock_clock_outlined,
                                  iconColor: palette.fx,
                                  label: l10n.txDetailLockedRateLabel,
                                  value:
                                      '1 ${expense.currency} → ${expense.exchangeRate.toStringAsFixed(4)} ${state.baseCurrency}',
                                  tabular: true,
                                ),
                              ],
                              if (linkedGroup != null &&
                                  linkedGroup.currency != expense.currency &&
                                  expense.groupAmount != null) ...[
                                const Divider(indent: 52),
                                _DetailRow(
                                  icon: Icons.account_balance_wallet_outlined,
                                  iconColor: palette.travel,
                                  label: l10n.txDetailGroupAmountLabel,
                                  value: CurrencyFormatter.format(
                                    expense.groupAmount!,
                                    linkedGroup.currency,
                                  ),
                                  tabular: true,
                                ),
                              ],
                              const Divider(indent: 52),
                              _DetailRow(
                                icon: Icons.notes_rounded,
                                iconColor: palette.inkPrimary,
                                label: l10n.txDetailNoteLabel,
                                value: noteText.isNotEmpty
                                    ? noteText
                                    : l10n.txDetailNoNote,
                                mutedValue: noteText.isEmpty,
                              ),
                            ],
                          ),
                        ),
                        if (linkedGroup != null &&
                            linkedGroup.mode == GroupMode.shared) ...[
                          const SizedBox(height: 16),
                          Builder(
                            builder: (context) {
                              final isSelf =
                                  expense.splitMode == ExpenseSplitMode.self;
                              final groupTotal = expense.groupAmount ??
                                  (expense.amount *
                                      state.rateBetween(
                                        expense.currency,
                                        linkedGroup.currency,
                                      ));
                              final rows =
                                  <(String, String, double, bool)>[];
                              if (!isSelf) {
                                if (expense.splits.isNotEmpty) {
                                  for (final s in expense.splits) {
                                    rows.add((
                                      s.userId,
                                      s.displayName.isNotEmpty
                                          ? s.displayName
                                          : s.userId,
                                      s.shareAmount,
                                      s.isSettled,
                                    ));
                                  }
                                } else if (linkedGroup.members.isNotEmpty) {
                                  final equal =
                                      groupTotal / linkedGroup.members.length;
                                  for (final m in linkedGroup.members) {
                                    rows.add((m.userId, m.name, equal, false));
                                  }
                                }
                              }
                              return Card(
                                key: const ValueKey(
                                  'tx_detail_split_breakdown',
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(14),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        l10n.txDetailSplitBreakdownTitle,
                                        style: theme.textTheme.labelLarge
                                            ?.copyWith(
                                          color: palette.inkMuted,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      if (isSelf)
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.person_outline_rounded,
                                              size: 18,
                                              color: theme.colorScheme.primary,
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                l10n.txDetailSelfPaySummary,
                                                style: theme
                                                    .textTheme.bodyMedium
                                                    ?.copyWith(
                                                  color: palette.inkPrimary,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ),
                                          ],
                                        )
                                      else
                                        for (var i = 0; i < rows.length; i++) ...[
                                          Builder(
                                            builder: (context) {
                                              final uid = rows[i].$1;
                                              final name = rows[i].$2;
                                              final share = rows[i].$3;
                                              final settled = rows[i].$4;
                                              final isPayer = uid.isNotEmpty &&
                                                  uid == expense.paidByUserId;
                                              final canSettle = uid.isNotEmpty &&
                                                  !isPayer &&
                                                  (linkedGroup.isOwner ||
                                                      uid == state.userId ||
                                                      expense.paidByUserId ==
                                                          state.userId);
                                              return Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  vertical: 5,
                                                ),
                                                child: Row(
                                                  children: [
                                                    Expanded(
                                                      child: Row(
                                                        children: [
                                                          Flexible(
                                                            child: Text(
                                                              name,
                                                              maxLines: 1,
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                              style: theme
                                                                  .textTheme
                                                                  .bodyMedium
                                                                  ?.copyWith(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w600,
                                                              ),
                                                            ),
                                                          ),
                                                          if (settled) ...[
                                                            const SizedBox(
                                                              width: 6,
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
                                                                    .savingsSoft,
                                                                borderRadius:
                                                                    BorderRadius
                                                                        .circular(
                                                                  5,
                                                                ),
                                                              ),
                                                              child: Text(
                                                                l10n.groupSplitSettledBadge,
                                                                style: theme
                                                                    .textTheme
                                                                    .labelSmall
                                                                    ?.copyWith(
                                                                  fontSize: 10,
                                                                  color: palette
                                                                      .savings,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w700,
                                                                ),
                                                              ),
                                                            ),
                                                          ],
                                                        ],
                                                      ),
                                                    ),
                                                    const SizedBox(width: 8),
                                                    AmountText(
                                                      amount: share,
                                                      currency:
                                                          linkedGroup.currency,
                                                      style: theme
                                                          .textTheme.bodyMedium
                                                          ?.copyWith(
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color: settled
                                                            ? palette.inkMuted
                                                            : null,
                                                      ),
                                                    ),
                                                    if (canSettle) ...[
                                                      const SizedBox(width: 8),
                                                      TextButton(
                                                        key: ValueKey(
                                                          'split_settle_btn_$uid',
                                                        ),
                                                        onPressed: () async {
                                                          try {
                                                            await ref
                                                                .read(
                                                                  financeUiProvider
                                                                      .notifier,
                                                                )
                                                                .toggleExpenseMemberSettled(
                                                                  groupId:
                                                                      linkedGroup
                                                                          .id,
                                                                  expenseId:
                                                                      expense
                                                                          .id,
                                                                  userId: uid,
                                                                  settled:
                                                                      !settled,
                                                                );
                                                            if (!context
                                                                .mounted) {
                                                              return;
                                                            }
                                                            AppAlert.success(
                                                              context,
                                                              l10n.groupSplitSettledSnack,
                                                            );
                                                          } on ApiException catch (e) {
                                                            if (!context
                                                                .mounted) {
                                                              return;
                                                            }
                                                            AppAlert.error(
                                                              context,
                                                              e.message,
                                                            );
                                                          }
                                                        },
                                                        style: TextButton
                                                            .styleFrom(
                                                          padding:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                            horizontal: 8,
                                                            vertical: 4,
                                                          ),
                                                          minimumSize:
                                                              Size.zero,
                                                          tapTargetSize:
                                                              MaterialTapTargetSize
                                                                  .shrinkWrap,
                                                        ),
                                                        child: Text(
                                                          settled
                                                              ? l10n
                                                                  .groupSplitMarkUnsettled
                                                              : l10n
                                                                  .groupSplitMarkSettled,
                                                        ),
                                                      ),
                                                    ],
                                                  ],
                                                ),
                                              );
                                            },
                                          ),
                                          if (i < rows.length - 1)
                                            const Divider(height: 8),
                                        ],
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                        const SizedBox(height: 22),
                        FilledButton.icon(
                          onPressed: () => showQuickAddExpenseSheet(
                            context,
                            existingExpense: expense,
                            onDeleted: leaveAfterDelete,
                          ),
                          icon: const Icon(Icons.edit_outlined, size: 19),
                          label: Text(l10n.commonEdit),
                        ),
                        const SizedBox(height: 10),
                        FilledButton.icon(
                          onPressed: () => _confirmAndDelete(
                            context,
                            ref,
                            expense,
                            leaveAfterDelete,
                          ),
                          style: FilledButton.styleFrom(
                            backgroundColor: palette.actionDestructive,
                            foregroundColor: Colors.white,
                          ),
                          icon:
                              const Icon(Icons.delete_outline_rounded, size: 19),
                          label: Text(l10n.commonDelete),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    this.tabular = false,
    this.mutedValue = false,
    this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final bool tabular;
  final bool mutedValue;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.palette;

    final content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(icon, size: 20, color: iconColor),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: palette.inkMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: mutedValue ? FontWeight.w400 : FontWeight.w600,
                    color: mutedValue ? palette.inkMuted : palette.inkPrimary,
                    fontFeatures: tabular
                        ? const [FontFeature.tabularFigures()]
                        : null,
                  ),
                ),
              ],
            ),
          ),
          if (onTap != null) ...[
            const SizedBox(width: 8),
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: palette.inkMuted,
            ),
          ],
        ],
      ),
    );

    if (onTap == null) return content;
    return InkWell(onTap: onTap, child: content);
  }
}
