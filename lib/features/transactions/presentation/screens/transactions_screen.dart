import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/l10n_extensions.dart';
import '../../../../core/state/finance_ui_provider.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/amount_text.dart';
import '../../../../core/widgets/empty_state_view.dart';

enum _TxFilter { all, daily, group, income }

class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  final _searchController = TextEditingController();
  _TxFilter _filter = _TxFilter.all;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(financeUiProvider);
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final localeTag = context.localeTag;
    final query = _searchController.text.trim().toLowerCase();

    final filtered = state.transactions.where((tx) {
      final matchesFilter = switch (_filter) {
        _TxFilter.all => true,
        _TxFilter.daily =>
          tx.type == TransactionType.expense && tx.scope == ExpenseScope.daily,
        _TxFilter.group =>
          tx.type == TransactionType.expense && tx.scope == ExpenseScope.group,
        _TxFilter.income => tx.type == TransactionType.income,
      };
      if (!matchesFilter) return false;
      if (query.isEmpty) return true;

      final category = state.categoryById(tx.categoryId);
      final catName = (category?.name ?? '').toLowerCase();
      final localizedCatName = localizedCategoryName(category, l10n).toLowerCase();
      final groupName =
          (tx.groupId != null ? state.groupById(tx.groupId!)?.name ?? '' : '')
              .toLowerCase();
      return tx.note.toLowerCase().contains(query) ||
          catName.contains(query) ||
          localizedCatName.contains(query) ||
          groupName.contains(query) ||
          tx.currency.toLowerCase().contains(query);
    }).toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    // Group transactions by calendar day for clean chronological browsing.
    final grouped = <DateTime, List<FinanceTransaction>>{};
    for (final tx in filtered) {
      final dayKey = DateTime(tx.date.year, tx.date.month, tx.date.day);
      grouped.putIfAbsent(dayKey, () => []).add(tx);
    }
    final sortedDays = grouped.keys.toList()..sort((a, b) => b.compareTo(a));

    return Scaffold(
      appBar: AppBar(title: Text(l10n.txTitle)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Column(
            children: [
              // Search input
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
                child: TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: l10n.txSearchHint,
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: query.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() {});
                            },
                            icon: const Icon(Icons.close_rounded),
                          )
                        : null,
                  ),
                ),
              ),

              // Mode & type filter chips
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    for (final entry in [
                      (_TxFilter.all, l10n.txFilterAll),
                      (_TxFilter.daily, l10n.txFilterDaily),
                      (_TxFilter.group, l10n.txFilterGroup),
                      (_TxFilter.income, l10n.txFilterIncome),
                    ])
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(entry.$2),
                          selected: _filter == entry.$1,
                          onSelected: (_) => setState(() => _filter = entry.$1),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),

              // Date-grouped list or empty state
              Expanded(
                child: sortedDays.isEmpty
                    ? EmptyStateView(
                        icon: Icons.filter_list_off_rounded,
                        title: l10n.txEmptyTitle,
                        subtitle: l10n.txEmptySubtitle,
                        actionLabel: l10n.txResetFilters,
                        onAction: () {
                          _searchController.clear();
                          setState(() => _filter = _TxFilter.all);
                        },
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                        itemCount: sortedDays.length,
                        itemBuilder: (context, index) {
                          final day = sortedDays[index];
                          final items = grouped[day]!;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding:
                                      const EdgeInsets.only(left: 4, bottom: 8),
                                  child: Text(
                                    CurrencyFormatter.formatDayHeader(
                                      day,
                                      locale: localeTag,
                                      todayLabel: l10n.commonToday,
                                      yesterdayLabel: l10n.commonYesterday,
                                    ),
                                    style:
                                        theme.textTheme.labelMedium?.copyWith(
                                      color:
                                          theme.colorScheme.onSurfaceVariant,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Card(
                                  child: Column(
                                    children: [
                                      for (var i = 0; i < items.length; i++) ...[
                                        _TransactionTile(
                                          tx: items[i],
                                          state: state,
                                        ),
                                        if (i < items.length - 1)
                                          const Divider(),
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
            ],
          ),
        ),
      ),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  const _TransactionTile({required this.tx, required this.state});

  final FinanceTransaction tx;
  final FinanceUiState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final category = state.categoryById(tx.categoryId);
    final group = tx.groupId != null ? state.groupById(tx.groupId!) : null;

    final tone = switch (tx.type) {
      TransactionType.income => AmountTone.income,
      TransactionType.expense => AmountTone.expense,
    };

    final signedAmount =
        tx.type == TransactionType.expense ? -tx.amount : tx.amount;

    final subtitleParts = <String>[
      localizedCategoryName(category, l10n),
      if (group != null) group.name,
    ];

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      leading: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(category?.icon ?? Icons.receipt_outlined, size: 20),
      ),
      title: Row(
        children: [
          Expanded(
            child: Text(
              tx.note,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (tx.scope == ExpenseScope.group) ...[
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: theme.colorScheme.secondary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                l10n.commonGroup,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.secondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ],
      ),
      subtitle: Text(
        subtitleParts.join(' · '),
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
