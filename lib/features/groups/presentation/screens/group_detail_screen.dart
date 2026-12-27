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
import '../../../../core/widgets/budget_progress_bar.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../transactions/presentation/widgets/quick_add_transaction_sheet.dart';
import '../widgets/currency_converter_sheet.dart';
import '../widgets/group_editor_sheet.dart';

/// Travel / Event Group Detail screen with committed indigo budget header,
/// home-currency FX summary, 6-digit Invitation Number sharing, member splits,
/// and group expenses list with locked conversion rates.
class GroupDetailScreen extends ConsumerWidget {
  const GroupDetailScreen({super.key, required this.groupId});

  final String groupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(financeUiProvider);
    final group = state.groupById(groupId);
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
    final hasBudget = group.budgetAmount > 0;
    final remaining = group.budgetAmount - spent;
    final isOver = hasBudget && remaining < 0;
    final homeSpent = state.spentForGroupInHomeCurrency(group);
    final isForeign = group.currency != state.baseCurrency;
    final groupExpenses = state.expensesForGroup(group.id);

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
                                    initialTo: state.baseCurrency,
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
                                if (group.isOwner)
                                  PopupMenuButton<String>(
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

                                      if (action == 'edit') {
                                        await showGroupEditorSheet(
                                          context,
                                          existing: group,
                                          onDeleted: leaveAfterDelete,
                                        );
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
                                                state.baseCurrency,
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
                                              state.baseCurrency,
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
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text(l10n.commonCopied),
                                            ),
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
                                            final messenger =
                                                ScaffoldMessenger.of(context);
                                            try {
                                              await ref
                                                  .read(
                                                    financeUiProvider.notifier,
                                                  )
                                                  .regenerateInviteCode(
                                                    group.id,
                                                  );
                                              if (!context.mounted) return;
                                              messenger.showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    l10n.groupDetailCodeRegenerated,
                                                  ),
                                                ),
                                              );
                                            } on ApiException catch (e) {
                                              if (!context.mounted) return;
                                              messenger.showSnackBar(
                                                SnackBar(
                                                  content: Text(e.message),
                                                ),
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
                                        trailing: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                          children: [
                                            Text(
                                              isOwed
                                                  ? l10n.groupDetailGetsBack
                                                  : l10n.groupDetailOwes,
                                              style: theme.textTheme.labelSmall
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
                                              style: theme.textTheme.bodyMedium
                                                  ?.copyWith(
                                                fontWeight: FontWeight.w700,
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
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],

                        // Group Expenses Ledger
                        SectionHeader(
                          title: l10n
                              .groupDetailExpensesCount(groupExpenses.length),
                        ),
                        const SizedBox(height: 10),
                        if (groupExpenses.isEmpty)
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
                        else
                          Card(
                            child: Column(
                              children: [
                                for (var i = 0;
                                    i < groupExpenses.length;
                                    i++) ...[
                                  Builder(
                                    builder: (context) {
                                      final tx = groupExpenses[i];
                                      final cat =
                                          state.categoryById(tx.categoryId);
                                      final pm = state.paymentMethodById(
                                        tx.paymentMethodId,
                                      );
                                      final dateLabel =
                                          CurrencyFormatter.formatShortDate(
                                        tx.date,
                                        locale: localeTag,
                                      );
                                      return InkWell(
                                        onTap: () => context.push(
                                          '/transactions/${tx.id}',
                                        ),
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
                                                  color: (cat?.color ??
                                                          palette.inkMuted)
                                                      .withValues(alpha: 0.14),
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                ),
                                                child: Icon(
                                                  cat?.icon ??
                                                      Icons.receipt_outlined,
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
                                                    Text(
                                                      localizedExpenseTitle(
                                                        tx,
                                                        l10n,
                                                      ),
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: theme
                                                          .textTheme.bodyMedium
                                                          ?.copyWith(
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 2),
                                                    Text(
                                                      '${localizedCategoryName(cat, l10n)} · ${localizedPaymentMethodName(pm, l10n)} · $dateLabel',
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: theme
                                                          .textTheme.bodySmall,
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
                                                    tone: AmountTone.expense,
                                                    style: theme
                                                        .textTheme.bodyMedium
                                                        ?.copyWith(
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                                  ),
                                                  if (tx.currency !=
                                                      state.baseCurrency)
                                                    Text(
                                                      '≈ ${CurrencyFormatter.format(tx.baseAmount, state.baseCurrency)}',
                                                      style: theme
                                                          .textTheme.labelSmall
                                                          ?.copyWith(
                                                        color: palette.fx,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        fontFeatures: const [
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
                                  if (i < groupExpenses.length - 1)
                                    const Divider(indent: 62),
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
