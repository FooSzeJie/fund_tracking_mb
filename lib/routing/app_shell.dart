import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../core/l10n/l10n_extensions.dart';
import '../features/transactions/presentation/widgets/quick_add_transaction_sheet.dart';

/// Responsive persistent navigation shell:
/// - Phones (< 768px): Bottom NavigationBar + FloatingActionButton
/// - Tablets (>= 768px): Compact left NavigationRail + Quick Add button
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _onDestinationSelected(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isTablet = width >= 768;
    final l10n = context.l10n;

    // Keep destination index order synced with StatefulShellRoute branches in app_router.dart.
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
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: FloatingActionButton(
                  heroTag: 'rail_quick_add',
                  onPressed: () => showQuickAddTransactionSheet(context),
                  tooltip: l10n.quickAddTooltip,
                  child: const Icon(Icons.add_rounded),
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

    return Scaffold(
      body: navigationShell,
      floatingActionButton: FloatingActionButton(
        heroTag: 'phone_quick_add',
        onPressed: () => showQuickAddTransactionSheet(context),
        tooltip: l10n.quickAddTooltip,
        child: const Icon(Icons.add_rounded),
      ),
      // Hairline top divider separates the flat bottom bar from white cards
      // scrolling behind it, matching the VerticalDivider on NavigationRail.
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
