import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../core/l10n/l10n_extensions.dart';
import '../core/state/finance_ui_provider.dart';
import '../features/transactions/presentation/widgets/quick_add_transaction_sheet.dart';

/// Responsive adaptive shell for Indigo Pocket Book:
/// - Phones (< 768dp): Bottom NavigationBar with hairline divider + Indigo Quick Add FAB
/// - Tablets (>= 768dp): Compact left NavigationRail + Indigo Quick Add FAB
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _onDestinationSelected(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  void _openQuickAdd(BuildContext context, WidgetRef ref) {
    final state = ref.read(financeUiProvider);
    final onGroupsTab = navigationShell.currentIndex == 1;
    final preferredGroups = state.visibleSortedGroups.isNotEmpty
        ? state.visibleSortedGroups
        : state.groups;
    final presetGroupId =
        onGroupsTab && preferredGroups.isNotEmpty ? preferredGroups.first.id : null;
    showQuickAddExpenseSheet(context, presetGroupId: presetGroupId);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final width = MediaQuery.sizeOf(context).width;
    final isTablet = width >= 768;
    final l10n = context.l10n;

    // Order matches StatefulShellRoute branches: Home (0), Groups (1), Activity (2), Profile (3).
    final destinations = [
      (Icons.home_outlined, Icons.home_rounded, l10n.navHome),
      (Icons.luggage_outlined, Icons.luggage_rounded, l10n.navGroups),
      (Icons.receipt_long_outlined, Icons.receipt_long_rounded, l10n.navActivity),
      (Icons.person_outline_rounded, Icons.person_rounded, l10n.navProfile),
    ];

    if (isTablet) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: navigationShell.currentIndex,
              onDestinationSelected: _onDestinationSelected,
              labelType: NavigationRailLabelType.all,
              leading: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: FloatingActionButton(
                  heroTag: 'rail_quick_add',
                  onPressed: () => _openQuickAdd(context, ref),
                  tooltip: l10n.quickAddTooltip,
                  child: const Icon(Icons.add_rounded, size: 26),
                ),
              ),
              destinations: [
                for (final item in destinations)
                  NavigationRailDestination(
                    icon: Icon(item.$1),
                    selectedIcon: Icon(item.$2),
                    label: Text(item.$3),
                  ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(child: navigationShell),
          ],
        ),
      );
    }

    final showQuickAddFab = navigationShell.currentIndex != 3;

    return Scaffold(
      body: navigationShell,
      floatingActionButton: showQuickAddFab
          ? FloatingActionButton(
              heroTag: 'phone_quick_add',
              onPressed: () => _openQuickAdd(context, ref),
              tooltip: l10n.quickAddTooltip,
              child: const Icon(Icons.add_rounded, size: 26),
            )
          : null,
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Divider(height: 1),
          NavigationBar(
            selectedIndex: navigationShell.currentIndex,
            onDestinationSelected: _onDestinationSelected,
            destinations: [
              for (final item in destinations)
                NavigationDestination(
                  icon: Icon(item.$1),
                  selectedIcon: Icon(item.$2),
                  label: item.$3,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
