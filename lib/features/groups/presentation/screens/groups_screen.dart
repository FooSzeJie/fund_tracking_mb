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
import '../../../../core/widgets/budget_progress_bar.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../widgets/currency_converter_sheet.dart';
import '../widgets/group_editor_sheet.dart';

/// Travel & Special-Situation Groups screen.
/// Strictly separated from Daily Spending & Monthly View, with Personal/Shared
/// creation, 6-digit Invitation Number joining, and a quick Travel FX Converter.
class GroupsScreen extends ConsumerWidget {
  const GroupsScreen({super.key});

  Future<void> _showCreateGroupSheet(BuildContext context, WidgetRef ref) {
    return showGroupEditorSheet(context);
  }

  Future<void> _showJoinGroupSheet(BuildContext context, WidgetRef ref) {
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const _JoinGroupSheet(),
    );
  }

  PopupMenuItem<GroupSortMode> _buildSortMenuItem(
    BuildContext context, {
    required GroupSortMode value,
    required GroupSortMode current,
    required IconData icon,
    required String label,
  }) {
    final theme = Theme.of(context);
    final palette = context.palette;
    final selected = value == current;
    return PopupMenuItem<GroupSortMode>(
      value: value,
      child: Row(
        children: [
          Icon(
            icon,
            size: 18,
            color: selected ? theme.colorScheme.primary : palette.inkMuted,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? theme.colorScheme.primary : palette.inkPrimary,
              ),
            ),
          ),
          if (selected)
            Icon(
              Icons.check_rounded,
              size: 18,
              color: theme.colorScheme.primary,
            ),
        ],
      ),
    );
  }

  Future<void> _showManageGroupsSheet(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const _ManageGroupsSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(financeUiProvider);
    final notifier = ref.read(financeUiProvider.notifier);
    final theme = Theme.of(context);
    final palette = context.palette;
    final l10n = context.l10n;
    final visibleGroups = state.visibleSortedGroups;
    final hiddenCount = state.hiddenGroupsCount;
    final hasManageBadge = hiddenCount > 0 ||
        state.groupModeFilter != GroupModeFilter.all ||
        state.showHiddenGroups;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.groupsTitle),
        actions: [
          IconButton(
            onPressed: () => showCurrencyConverterSheet(
              context,
              initialFrom: visibleGroups.isNotEmpty
                  ? visibleGroups.first.currency
                  : (state.groups.isNotEmpty
                      ? state.groups.first.currency
                      : 'SGD'),
              initialTo: state.baseCurrency,
            ),
            tooltip: l10n.groupsConverterTooltip,
            icon: const Icon(Icons.currency_exchange_rounded),
          ),
          TextButton(
            onPressed: () => _showJoinGroupSheet(context, ref),
            child: Text(l10n.groupsJoinButton),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: FilledButton.tonalIcon(
              onPressed: () => _showCreateGroupSheet(context, ref),
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 38),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                backgroundColor: theme.colorScheme.primaryContainer,
                foregroundColor: theme.colorScheme.onPrimaryContainer,
              ),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(l10n.groupsNewButton),
            ),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isTablet = constraints.maxWidth >= 768;

          if (state.groups.isEmpty) {
            return RefreshIndicator(
              onRefresh: notifier.refreshAllData,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: EmptyStateView(
                      icon: Icons.luggage_outlined,
                      title: l10n.groupsEmptyTitle,
                      subtitle: l10n.groupsEmptySubtitle,
                      actionLabel: l10n.btnCreateGroup,
                      onAction: () => _showCreateGroupSheet(context, ref),
                    ),
                  ),
                ],
              ),
            );
          }

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: RefreshIndicator(
                onRefresh: notifier.refreshAllData,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                  // Quiet Travel-Separation Scope Banner
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: palette.travelSoft,
                          borderRadius: BorderRadius.circular(11),
                          border: Border.all(
                            color: palette.travel.withValues(alpha: 0.25),
                          ),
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
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: palette.travel,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Clean Sort Menu + Pinned Manage Visibility Bar (zero clipped chips)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                      child: SizedBox(
                        width: double.infinity,
                        child: Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                          PopupMenuButton<GroupSortMode>(
                            initialValue: state.groupSortMode,
                            onSelected: notifier.setGroupSortMode,
                            position: PopupMenuPosition.under,
                            itemBuilder: (context) => [
                              _buildSortMenuItem(
                                context,
                                value: GroupSortMode.latestUpdated,
                                current: state.groupSortMode,
                                icon: Icons.update_rounded,
                                label: l10n.groupsSortLatestUpdated,
                              ),
                              _buildSortMenuItem(
                                context,
                                value: GroupSortMode.lastTouched,
                                current: state.groupSortMode,
                                icon: Icons.history_rounded,
                                label: l10n.groupsSortLastTouched,
                              ),
                              _buildSortMenuItem(
                                context,
                                value: GroupSortMode.customOrder,
                                current: state.groupSortMode,
                                icon: Icons.swap_vert_rounded,
                                label: l10n.groupsSortCustomOrder,
                              ),
                            ],
                            child: Container(
                              constraints: const BoxConstraints(minHeight: 48),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: palette.ledgerSheet,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: theme.brightness == Brightness.dark
                                      ? AppColors.controlBorderDark
                                      : AppColors.controlBorderLight,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.sort_rounded,
                                    size: 18,
                                    color: theme.colorScheme.primary,
                                  ),
                                  const SizedBox(width: 7),
                                  Text(
                                    switch (state.groupSortMode) {
                                      GroupSortMode.latestUpdated =>
                                        l10n.groupsSortLatestUpdated,
                                      GroupSortMode.lastTouched =>
                                        l10n.groupsSortLastTouched,
                                      GroupSortMode.customOrder =>
                                        l10n.groupsSortCustomOrder,
                                    },
                                    style:
                                        theme.textTheme.labelMedium?.copyWith(
                                      color: palette.inkPrimary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    size: 18,
                                    color: palette.inkMuted,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          ChoiceChip(
                            showCheckmark: false,
                            avatar: Icon(
                              Icons.tune_rounded,
                              size: 16,
                              color: hasManageBadge
                                  ? theme.colorScheme.onPrimaryContainer
                                  : palette.inkMuted,
                            ),
                            label: Text(
                              hiddenCount > 0
                                  ? l10n.groupsManageWithHidden(hiddenCount)
                                  : l10n.groupsManageButton,
                            ),
                            selected: hasManageBadge,
                            onSelected: (_) => _showManageGroupsSheet(context),
                          ),
                        ],
                      ),
                      ),
                    ),
                  ),

                  // Filtered / All-Hidden Recovery State
                  if (visibleGroups.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 72),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            EmptyStateView(
                              icon: Icons.visibility_off_outlined,
                              title: l10n.groupsFilteredEmptyTitle,
                              subtitle: l10n.groupsFilteredEmptySubtitle,
                              actionLabel: l10n.groupsFilteredEmptyAction,
                              onAction: () => _showManageGroupsSheet(context),
                            ),
                            TextButton(
                              onPressed: notifier.showAllGroups,
                              child: Text(l10n.groupsShowAllAction),
                            ),
                          ],
                        ),
                      ),
                    )
                  // Travel / Event Group Cards (intrinsic height rows on tablet for safe text scaling)
                  else if (isTablet)
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 104),
                      sliver: SliverList.separated(
                        itemCount: (visibleGroups.length / 2).ceil(),
                        separatorBuilder: (_, _) => const SizedBox(height: 14),
                        itemBuilder: (context, rowIndex) {
                          final first = visibleGroups[rowIndex * 2];
                          final secondIndex = rowIndex * 2 + 1;
                          final second = secondIndex < visibleGroups.length
                              ? visibleGroups[secondIndex]
                              : null;
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: _TravelGroupCard(
                                  group: first,
                                  state: state,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: second != null
                                    ? _TravelGroupCard(
                                        group: second,
                                        state: state,
                                      )
                                    : const SizedBox.shrink(),
                              ),
                            ],
                          );
                        },
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 104),
                      sliver: SliverList.separated(
                        itemCount: visibleGroups.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) => _TravelGroupCard(
                          group: visibleGroups[index],
                          state: state,
                        ),
                      ),
                    ),
                ],
              ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _TravelGroupCard extends ConsumerWidget {
  const _TravelGroupCard({required this.group, required this.state});

  final TravelGroup group;
  final FinanceUiState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final palette = context.palette;
    final l10n = context.l10n;

    final spent = state.spentForGroup(group);
    final hasBudget = group.budgetAmount > 0;
    final remaining = group.budgetAmount - spent;
    final isOver = hasBudget && remaining < 0;
    final pct = !hasBudget
        ? 0
        : ((spent / group.budgetAmount) * 100).round();
    final groupHomeCurrency = state.effectiveHomeCurrencyForGroup(group);
    final homeSpent = state.spentForGroupInHomeCurrency(group);
    final isForeign = group.currency != groupHomeCurrency;
    final isShared = group.mode == GroupMode.shared;
    final isHidden = !group.isVisible;

    return Opacity(
      opacity: isHidden ? 0.72 : 1.0,
      child: Card(
        child: InkWell(
          onTap: () {
            ref.read(financeUiProvider.notifier).touchGroup(group.id);
            context.push('/groups/${group.id}');
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title, Mode / Hidden tags & Overflow Edit/Hide/Delete menu
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            group.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium,
                          ),
                          if (group.description.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              group.description,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        alignment: WrapAlignment.end,
                        children: [
                          if (isHidden)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: palette.ledgerWell,
                                borderRadius: BorderRadius.circular(7),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.visibility_off_outlined,
                                    size: 12,
                                    color: palette.inkMuted,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    l10n.groupsHiddenBadge,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: palette.inkMuted,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: isShared
                                  ? palette.travelSoft
                                  : theme.colorScheme.primaryContainer,
                              borderRadius: BorderRadius.circular(7),
                            ),
                            child: Text(
                              isShared
                                  ? l10n.groupsSharedCount(
                                      group.members.isNotEmpty
                                          ? group.members.length
                                          : group.memberCount,
                                    )
                                  : l10n.commonPersonal,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: isShared
                                    ? palette.travel
                                    : theme.colorScheme.onPrimaryContainer,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    PopupMenuButton<String>(
                      tooltip: l10n.groupsMoreOptionsTooltip(group.name),
                      padding: EdgeInsets.zero,
                      icon: Icon(
                        Icons.more_vert_rounded,
                        size: 20,
                        color: palette.inkMuted,
                      ),
                      onSelected: (action) async {
                        if (action == 'edit') {
                          await showGroupEditorSheet(context, existing: group);
                        } else if (action == 'toggle_visibility') {
                          ref
                              .read(financeUiProvider.notifier)
                              .setGroupVisibility(group.id, !group.isVisible);
                        } else if (action == 'delete') {
                          await confirmAndDeleteGroup(context, ref, group);
                        }
                      },
                      itemBuilder: (context) => [
                        if (group.isOwner)
                          PopupMenuItem<String>(
                            value: 'edit',
                            child: Row(
                              children: [
                                const Icon(Icons.edit_outlined, size: 18),
                                const SizedBox(width: 10),
                                Text(l10n.commonEdit),
                              ],
                            ),
                          ),
                        PopupMenuItem<String>(
                          value: 'toggle_visibility',
                          child: Row(
                            children: [
                              Icon(
                                group.isVisible
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                size: 18,
                              ),
                              const SizedBox(width: 10),
                              Text(
                                group.isVisible
                                    ? l10n.groupsHideAction
                                    : l10n.groupsShowAction,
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
              const SizedBox(height: 16),

              // Hero Remaining Money (budgeted) or Total Spent (open-spending / no budget)
              if (hasBudget) ...[
                SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.end,
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isOver
                                ? l10n.groupsOverBudgetTitle
                                : l10n.groupsRemainingMoney,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color:
                                  isOver ? palette.expense : palette.inkMuted,
                            ),
                          ),
                          const SizedBox(height: 2),
                          AmountText(
                            amount: remaining,
                            currency: group.currency,
                            tone: isOver
                                ? AmountTone.expense
                                : AmountTone.neutral,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.4,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment:
                            MediaQuery.textScalerOf(context).scale(1.0) > 1.25
                                ? CrossAxisAlignment.start
                                : CrossAxisAlignment.end,
                        children: [
                          Text(
                            l10n.groupsPercentUsed(pct),
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: isOver
                                  ? palette.expense
                                  : palette.inkPrimary,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${CurrencyFormatter.format(spent, group.currency)} / ${CurrencyFormatter.format(group.budgetAmount, group.currency)}',
                            style: theme.textTheme.labelSmall?.copyWith(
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
                const SizedBox(height: 12),
                BudgetProgressBar(
                  spent: spent,
                  budget: group.budgetAmount,
                  height: 8,
                ),
              ] else ...[
                SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.end,
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.groupDetailTotalSpent,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: palette.inkMuted,
                            ),
                          ),
                          const SizedBox(height: 2),
                          AmountText(
                            amount: spent,
                            currency: group.currency,
                            tone: AmountTone.neutral,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.4,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: palette.ledgerWell,
                          borderRadius: BorderRadius.circular(7),
                          border: Border.all(color: palette.hairline),
                        ),
                        child: Text(
                          l10n.groupsNoBudgetBadge,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: palette.inkMuted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              // Home-Currency Equivalent & Invite Code Footer
              if (isForeign || group.inviteCode != null) ...[
                const SizedBox(height: 12),
                const Divider(),
                const SizedBox(height: 10),
                Row(
                  children: [
                    if (isForeign)
                      Expanded(
                        child: Row(
                          children: [
                            Icon(
                              Icons.currency_exchange_rounded,
                              size: 14,
                              color: palette.fx,
                            ),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                l10n.groupsHomeSpentLabel(
                                  CurrencyFormatter.format(
                                    homeSpent,
                                    groupHomeCurrency,
                                  ),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: palette.fx,
                                  fontWeight: FontWeight.w700,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      const Spacer(),
                    if (group.inviteCode != null)
                      Semantics(
                        label:
                            '${l10n.groupDetailInviteNumber} ${group.inviteCode!.split('').join(' ')}',
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2.5,
                          ),
                          decoration: BoxDecoration(
                            color: palette.ledgerWell,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: ExcludeSemantics(
                            child: Text(
                              '# ${group.inviteCode}',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: palette.inkPrimary,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.8,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Modal sheet for configuring Group Type filter, hidden-group preview,
/// custom display sequence (drag or step buttons), and per-group visibility.
class _ManageGroupsSheet extends ConsumerWidget {
  const _ManageGroupsSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(financeUiProvider);
    final notifier = ref.read(financeUiProvider.notifier);
    final theme = Theme.of(context);
    final palette = context.palette;
    final l10n = context.l10n;
    final orderedGroups = state.groupsInCustomOrder;
    final maxSheetHeight = MediaQuery.sizeOf(context).height * 0.85;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxSheetHeight),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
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
                    l10n.groupsManageSheetTitle,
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
            const SizedBox(height: 4),
            Text(
              l10n.groupsManageSheetSubtitle,
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Group Mode Filter (All / Personal / Shared)
                    Text(
                      l10n.groupsFilterTypeLabel,
                      style: theme.textTheme.labelLarge,
                    ),
                    const SizedBox(height: 8),
                    SegmentedButton<GroupModeFilter>(
                      segments: [
                        ButtonSegment(
                          value: GroupModeFilter.all,
                          label: Text(l10n.txFilterAll),
                        ),
                        ButtonSegment(
                          value: GroupModeFilter.personal,
                          label: Text(l10n.commonPersonal),
                        ),
                        ButtonSegment(
                          value: GroupModeFilter.shared,
                          label: Text(l10n.commonShared),
                        ),
                      ],
                      selected: {state.groupModeFilter},
                      onSelectionChanged: (selection) =>
                          notifier.setGroupModeFilter(selection.first),
                    ),
                    const SizedBox(height: 14),

                    // Preview Hidden Groups Toggle
                    Card(
                      child: SwitchListTile(
                        value: state.showHiddenGroups,
                        onChanged: notifier.setShowHiddenGroups,
                        title: Text(
                          l10n.groupsShowHiddenTitle,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          l10n.groupsShowHiddenSubtitle,
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Custom Sequence & Per-Group Visibility List
                    Text(
                      l10n.groupsSequenceVisibilityTitle,
                      style: theme.textTheme.labelLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.groupsSequenceVisibilityHint,
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 10),
                    Card(
                      child: ReorderableListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        buildDefaultDragHandles: false,
                        itemCount: orderedGroups.length,
                        onReorderItem: notifier.reorderGroups,
                        itemBuilder: (context, index) {
                          final group = orderedGroups[index];
                          final isShared = group.mode == GroupMode.shared;
                          final meta =
                              '${group.currency} · ${isShared ? l10n.commonShared : l10n.commonPersonal}'
                              '${group.isVisible ? '' : ' · ${l10n.groupsHiddenBadge}'}';

                          return Container(
                            key: ValueKey('manage_${group.id}'),
                            decoration: BoxDecoration(
                              color: palette.ledgerSheet,
                              border: index == orderedGroups.length - 1
                                  ? null
                                  : Border(
                                      bottom: BorderSide(
                                        color: palette.hairline,
                                        width: 1,
                                      ),
                                    ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 8,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      ReorderableDragStartListener(
                                        index: index,
                                        child: ExcludeSemantics(
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 10,
                                            ),
                                            child: Icon(
                                              Icons.drag_indicator_rounded,
                                              size: 20,
                                              color: palette.inkMuted,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Expanded(
                                        child: Opacity(
                                          opacity: group.isVisible ? 1.0 : 0.6,
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                group.name,
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style: theme
                                                    .textTheme.bodyMedium
                                                    ?.copyWith(
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                meta,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style:
                                                    theme.textTheme.bodySmall,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      Semantics(
                                        label: l10n.groupsVisibilityToggleLabel(
                                          group.name,
                                        ),
                                        child: Switch(
                                          key: ValueKey(
                                            'group_visibility_${group.id}',
                                          ),
                                          value: group.isVisible,
                                          onChanged: (value) =>
                                              notifier.setGroupVisibility(
                                            group.id,
                                            value,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (orderedGroups.length > 1)
                                    Padding(
                                      padding: const EdgeInsets.only(left: 34),
                                      child: Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 7,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: palette.ledgerWell,
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              '#${index + 1}',
                                              style: theme.textTheme.labelSmall
                                                  ?.copyWith(
                                                color: palette.inkMuted,
                                                fontWeight: FontWeight.w700,
                                                fontFeatures: const [
                                                  FontFeature.tabularFigures(),
                                                ],
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          IconButton(
                                            onPressed: index == 0
                                                ? null
                                                : () => notifier.moveGroupBy(
                                                      group.id,
                                                      -1,
                                                    ),
                                            tooltip: l10n.groupsMoveUpTooltip(
                                              group.name,
                                            ),
                                            icon: const Icon(
                                              Icons.keyboard_arrow_up_rounded,
                                              size: 20,
                                            ),
                                          ),
                                          IconButton(
                                            onPressed: index ==
                                                    orderedGroups.length - 1
                                                ? null
                                                : () => notifier.moveGroupBy(
                                                      group.id,
                                                      1,
                                                    ),
                                            tooltip: l10n.groupsMoveDownTooltip(
                                              group.name,
                                            ),
                                            icon: const Icon(
                                              Icons.keyboard_arrow_down_rounded,
                                              size: 20,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    if (state.hiddenGroupsCount > 0 ||
                        state.groupModeFilter != GroupModeFilter.all) ...[
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: notifier.showAllGroups,
                        child: Text(l10n.groupsShowAllAction),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _JoinGroupSheet extends ConsumerStatefulWidget {
  const _JoinGroupSheet();

  @override
  ConsumerState<_JoinGroupSheet> createState() => _JoinGroupSheetState();
}

class _JoinGroupSheetState extends ConsumerState<_JoinGroupSheet> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting || !_formKey.currentState!.validate()) return;
    final l10n = context.l10n;

    setState(() => _submitting = true);
    try {
      final result = await ref
          .read(financeUiProvider.notifier)
          .joinGroupByInviteCode(_codeController.text);
      if (!mounted) return;
      final msg = switch (result) {
        JoinGroupResult.joined => l10n.joinGroupSuccess,
        JoinGroupResult.alreadyMember => l10n.joinGroupAlreadyMember,
        JoinGroupResult.notFound => l10n.joinGroupNotFound,
      };
      AppAlert.show(
        context,
        msg,
        tone: result == JoinGroupResult.joined
            ? AppAlertTone.success
            : AppAlertTone.error,
      );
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
    final theme = Theme.of(context);
    final palette = context.palette;
    final l10n = context.l10n;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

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
                      l10n.joinGroupTitle,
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
              const SizedBox(height: 6),
              Text(
                l10n.joinGroupSubtitle,
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _codeController,
                autofocus: true,
                keyboardType: TextInputType.number,
                style: theme.textTheme.titleLarge?.copyWith(
                  letterSpacing: 4,
                  fontWeight: FontWeight.w800,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
                decoration: InputDecoration(
                  labelText: l10n.joinGroupCodeLabel,
                  hintText: l10n.joinGroupCodeHint,
                  prefixIcon: const Icon(Icons.pin_outlined),
                ),
                validator: (v) {
                  final trimmed = (v ?? '').trim();
                  if (trimmed.length < 4) return l10n.joinGroupCodeInvalid;
                  return null;
                },
              ),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: _submitting ? null : _submit,
                child: _submitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.joinGroupAction),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
