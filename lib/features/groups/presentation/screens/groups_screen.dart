import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/l10n_extensions.dart';
import '../../../../core/state/finance_ui_provider.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/amount_text.dart';
import '../../../../core/widgets/budget_progress_bar.dart';
import '../../../../core/widgets/empty_state_view.dart';

class GroupsScreen extends ConsumerWidget {
  const GroupsScreen({super.key});

  Future<void> _showCreateGroupDialog(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final descController = TextEditingController();
    final budgetController = TextEditingController();
    var mode = GroupMode.personal;
    var currency = ref.read(financeUiProvider).baseCurrency;
    var includeInMonthly = true;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final l10n = context.l10n;
            final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
            return Padding(
              padding: EdgeInsets.fromLTRB(20, 16, 20, bottomInset + 20),
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        l10n.groupsCreateSheetTitle,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 16),
                      SegmentedButton<GroupMode>(
                        segments: [
                          ButtonSegment(
                            value: GroupMode.personal,
                            label: Text(l10n.commonPersonal),
                            icon: const Icon(Icons.person_outline, size: 16),
                          ),
                          ButtonSegment(
                            value: GroupMode.shared,
                            label: Text(l10n.commonShared),
                            icon: const Icon(Icons.groups_outlined, size: 16),
                          ),
                        ],
                        selected: {mode},
                        onSelectionChanged: (selection) =>
                            setModalState(() => mode = selection.first),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: nameController,
                        decoration: InputDecoration(
                          labelText: l10n.fieldGroupName,
                          hintText: l10n.fieldGroupNameHint,
                        ),
                        validator: (v) => (v ?? '').trim().isEmpty
                            ? l10n.validationGroupName
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: descController,
                        decoration: InputDecoration(
                          labelText: l10n.fieldDescriptionOptional,
                          hintText: l10n.fieldDescriptionHint,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 3,
                            child: TextFormField(
                              controller: budgetController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              decoration: InputDecoration(
                                labelText: l10n.fieldStartingBudget,
                                hintText: '5000',
                              ),
                              validator: (v) {
                                final parsed =
                                    double.tryParse((v ?? '').trim());
                                if (parsed == null || parsed <= 0) {
                                  return l10n.validationBudgetPositive;
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            flex: 2,
                            child: DropdownButtonFormField<String>(
                              isExpanded: true,
                              initialValue: currency,
                              decoration: InputDecoration(
                                labelText: l10n.commonCurrency,
                              ),
                              items: CurrencyFormatter.supportedCurrencies
                                  .map(
                                    (c) => DropdownMenuItem(
                                      value: c,
                                      child: Text(c),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) {
                                  setModalState(() => currency = v);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        title: Text(l10n.groupsIncludeMonthlyTitle),
                        subtitle: Text(l10n.groupsIncludeMonthlySubtitle),
                        value: includeInMonthly,
                        onChanged: (v) =>
                            setModalState(() => includeInMonthly = v),
                      ),
                      const SizedBox(height: 14),
                      FilledButton(
                        onPressed: () {
                          if (!formKey.currentState!.validate()) return;
                          ref.read(financeUiProvider.notifier).addGroup(
                                name: nameController.text,
                                description: descController.text,
                                mode: mode,
                                currency: currency,
                                budgetAmount: double.parse(
                                  budgetController.text.trim(),
                                ),
                                includeInMonthlyReview: includeInMonthly,
                              );
                          Navigator.of(context).pop();
                        },
                        child: Text(l10n.btnCreateGroup),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    nameController.dispose();
    descController.dispose();
    budgetController.dispose();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(financeUiProvider);
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.groupsTitle),
        actions: [
          TextButton.icon(
            onPressed: () => _showCreateGroupDialog(context, ref),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: Text(l10n.groupsNewButton),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isTablet = constraints.maxWidth >= 768;
          if (state.groups.isEmpty) {
            return EmptyStateView(
              icon: Icons.luggage_outlined,
              title: l10n.groupsEmptyTitle,
              subtitle: l10n.groupsEmptySubtitle,
              actionLabel: l10n.btnCreateGroup,
              onAction: () => _showCreateGroupDialog(context, ref),
            );
          }

          Widget buildGroupCard(TravelGroup group) {
            final spent = state.spentForGroup(group);
            final remaining = group.budgetAmount - spent;
            final isOver = remaining < 0;
            final pct = group.budgetAmount <= 0
                ? 0
                : ((spent / group.budgetAmount) * 100).round();

            return Card(
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => context.push('/groups/${group.id}'),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              group.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              group.mode == GroupMode.shared
                                  ? l10n.groupsSharedCount(group.members.length)
                                  : l10n.commonPersonal,
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (group.description.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          group.description,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isOver
                                      ? l10n.groupsOverBudgetTitle
                                      : l10n.groupsRemainingMoney,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: isOver
                                        ? theme.colorScheme.error
                                        : theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                AmountText(
                                  amount: remaining,
                                  currency: group.currency,
                                  tone: isOver
                                      ? AmountTone.expense
                                      : AmountTone.neutral,
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Flexible(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  l10n.groupsPercentUsed(pct),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: isOver
                                        ? theme.colorScheme.error
                                        : theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${CurrencyFormatter.format(spent, group.currency)} / ${CurrencyFormatter.format(group.budgetAmount, group.currency)}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      BudgetProgressBar(
                        spent: spent,
                        budget: group.budgetAmount,
                        height: 9,
                      ),
                    ],
                  ),
                ),
              ),
            );
          }

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1000),
              child: isTablet
                  ? GridView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 14,
                        mainAxisSpacing: 14,
                        mainAxisExtent: 210,
                      ),
                      itemCount: state.groups.length,
                      itemBuilder: (context, index) =>
                          buildGroupCard(state.groups[index]),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
                      itemCount: state.groups.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 14),
                      itemBuilder: (context, index) =>
                          buildGroupCard(state.groups[index]),
                    ),
            ),
          );
        },
      ),
    );
  }
}
