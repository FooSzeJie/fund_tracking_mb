import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/l10n_extensions.dart';
import '../../../../core/state/finance_ui_provider.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/budget_progress_bar.dart';
import '../../../../core/widgets/section_header.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(financeUiProvider);
    final notifier = ref.read(financeUiProvider.notifier);
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navProfile)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: ListView(
            // Extra bottom clearance keeps the Sign Out button above the shell FAB.
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
            children: [
              // Profile summary card
              Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.all(14),
                  leading: CircleAvatar(
                    radius: 24,
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: theme.colorScheme.onPrimary,
                    child: Text(
                      state.userName.isNotEmpty
                          ? state.userName[0].toUpperCase()
                          : 'U',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  title: Text(
                    state.userName,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: Text(state.userEmail),
                ),
              ),
              const SizedBox(height: 22),

              // Monthly Category Budgets
              SectionHeader(title: l10n.settingsMonthlyBudgets),
              const SizedBox(height: 10),
              Card(
                child: Column(
                  children: [
                    for (var i = 0; i < state.budgets.length; i++) ...[
                      Builder(
                        builder: (context) {
                          final budget = state.budgets[i];
                          final category =
                              state.categoryById(budget.categoryId);
                          final spent =
                              state.spentForCategoryInMonth(budget.categoryId);
                          final isOver = spent > budget.limitAmount;

                          return Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      category?.icon ?? Icons.category_outlined,
                                      size: 18,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        localizedCategoryName(
                                          category,
                                          l10n,
                                          fallback: l10n.commonCategory,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Flexible(
                                      child: Text(
                                        '${CurrencyFormatter.format(spent, state.baseCurrency)} / ${CurrencyFormatter.format(budget.limitAmount, state.baseCurrency)}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        textAlign: TextAlign.end,
                                        style:
                                            theme.textTheme.bodySmall?.copyWith(
                                          fontWeight: FontWeight.w600,
                                          color: isOver
                                              ? theme.colorScheme.error
                                              : theme.colorScheme
                                                  .onSurfaceVariant,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                BudgetProgressBar(
                                  spent: spent,
                                  budget: budget.limitAmount,
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                      if (i < state.budgets.length - 1) const Divider(),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 22),

              // App Preferences
              SectionHeader(title: l10n.settingsPreferences),
              const SizedBox(height: 10),
              Card(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.currency_exchange_rounded, size: 20),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              l10n.settingsBaseCurrency,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          DropdownButton<String>(
                            value: state.baseCurrency,
                            underline: const SizedBox.shrink(),
                            items: CurrencyFormatter.supportedCurrencies
                                .map(
                                  (code) => DropdownMenuItem(
                                    value: code,
                                    child: Text(code),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) {
                              if (value != null) {
                                notifier.setBaseCurrency(value);
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                    const Divider(),
                    // Language selector (English / Simplified Chinese)
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.translate_rounded, size: 20),
                              const SizedBox(width: 10),
                              Text(
                                l10n.settingsLanguage,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            child: SegmentedButton<String>(
                              segments: [
                                ButtonSegment(
                                  value: 'en',
                                  label: Text(l10n.languageEnglish),
                                ),
                                ButtonSegment(
                                  value: 'zh',
                                  label: Text(l10n.languageChinese),
                                ),
                              ],
                              selected: {state.locale.languageCode},
                              onSelectionChanged: (selection) =>
                                  notifier.setLocale(Locale(selection.first)),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.settingsAppearance,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            child: SegmentedButton<ThemeMode>(
                              segments: [
                                ButtonSegment(
                                  value: ThemeMode.system,
                                  label: Text(l10n.themeSystem),
                                ),
                                ButtonSegment(
                                  value: ThemeMode.light,
                                  label: Text(l10n.themeLight),
                                ),
                                ButtonSegment(
                                  value: ThemeMode.dark,
                                  label: Text(l10n.themeDark),
                                ),
                              ],
                              selected: {state.themeMode},
                              onSelectionChanged: (selection) =>
                                  notifier.setThemeMode(selection.first),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              OutlinedButton.icon(
                onPressed: () {
                  notifier.setAuthenticated(false);
                  context.go('/login');
                },
                icon: Icon(
                  Icons.logout_rounded,
                  color: theme.colorScheme.error,
                ),
                label: Text(
                  l10n.btnSignOut,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
