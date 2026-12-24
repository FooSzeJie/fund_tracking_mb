import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personal_finance_tracking_mobile/app.dart';

void main() {
  testWidgets('Phone layout renders Home, navigates tabs, and opens Quick Add',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const ProviderScope(child: PersonalFinanceApp()));
    await tester.pumpAndSettle();

    // Home screen renders Monthly Review without Wallets & Accounts
    expect(find.text('Net Savings'), findsOneWidget);
    expect(find.text('Wallets & Accounts'), findsNothing);
    expect(find.byType(NavigationBar), findsOneWidget);

    // Verify bottom navigation order: Home (0), Groups (1), Activity (2), Profile (3)
    final navBar = tester.widget<NavigationBar>(find.byType(NavigationBar));
    final navLabels = navBar.destinations
        .map((d) => (d as NavigationDestination).label)
        .toList();
    expect(navLabels, ['Home', 'Groups', 'Activity', 'Profile']);

    // Navigate to Groups (2nd tab) and verify Japan Trip 2026
    await tester.tap(find.text('Groups'));
    await tester.pumpAndSettle();
    expect(find.text('Travel & Event Groups'), findsOneWidget);
    expect(find.text('Japan Trip 2026'), findsOneWidget);

    // Navigate to Activity (3rd tab) — Transfer filter is removed
    await tester.tap(find.text('Activity'));
    await tester.pumpAndSettle();
    expect(find.text('Transactions'), findsOneWidget);
    expect(find.text('Transfer'), findsNothing);

    // Navigate to Profile (4th tab) — Wallets & Accounts removed
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Preferences'), findsOneWidget);
    expect(find.text('Wallets & Accounts'), findsNothing);

    // Open Quick Add Transaction bottom sheet (Expense / Income only, no Account/Transfer)
    await tester.tap(find.byTooltip('Quick Add Transaction'));
    await tester.pumpAndSettle();
    expect(find.text('New Entry'), findsOneWidget);
    expect(find.text('Daily Use'), findsOneWidget);
    expect(find.text('Travel / Group'), findsOneWidget);
    expect(find.text('Transfer'), findsNothing);
    expect(find.text('Account / Wallet'), findsNothing);
  });

  testWidgets('Tablet viewport renders compact NavigationRail cleanly',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(900, 1024);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const ProviderScope(child: PersonalFinanceApp()));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text('Net Savings'), findsOneWidget);
  });

  testWidgets('Switching language in Profile updates UI between English and Chinese',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const ProviderScope(child: PersonalFinanceApp()));
    await tester.pumpAndSettle();

    // Open Profile tab directly from bottom navigation
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Preferences'), findsOneWidget);

    // Scroll Profile list to the Language switcher and tap 中文
    await tester.ensureVisible(find.text('中文'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('中文'));
    await tester.pumpAndSettle();

    // Profile screen & bottom nav translate to Simplified Chinese
    expect(find.text('偏好设置'), findsOneWidget);
    expect(find.text('首页'), findsOneWidget);
    expect(find.text('明细'), findsOneWidget);
    expect(find.text('群组'), findsOneWidget);
    expect(find.text('我的'), findsWidgets);

    // Switch back to Home tab and verify Chinese overview labels
    await tester.tap(find.text('首页'));
    await tester.pumpAndSettle();
    expect(find.text('净储蓄'), findsOneWidget);
  });
}
