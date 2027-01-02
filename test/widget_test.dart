import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personal_finance_tracking_mobile/app.dart';
import 'package:personal_finance_tracking_mobile/core/config/app_env.dart';
import 'package:personal_finance_tracking_mobile/core/config/app_version.dart';
import 'package:personal_finance_tracking_mobile/core/network/api_client.dart';
import 'package:personal_finance_tracking_mobile/core/network/finance_api_service.dart';
import 'package:personal_finance_tracking_mobile/core/services/receipt_scanner_service.dart';
import 'package:personal_finance_tracking_mobile/core/storage/auth_session_storage.dart';
import 'package:personal_finance_tracking_mobile/core/utils/csv_exporter.dart';
import 'package:personal_finance_tracking_mobile/core/utils/currency_formatter.dart';

import 'helpers/fake_finance_api_client.dart';

class _StubAppUpdateChecker implements AppUpdateChecker {
  _StubAppUpdateChecker(
    this.response, {
    this.downloadCompleter,
  });

  final AppUpdateCheckResponse? response;
  final Completer<void>? downloadCompleter;
  String? downloadedUrl;
  String? downloadedSavePath;

  @override
  Future<AppUpdateCheckResponse?> fetchLatestRelease({
    List<String> supportedAbis = const [],
  }) async =>
      response;

  @override
  Future<void> downloadApk({
    required String url,
    required String savePath,
    required void Function(int received, int total) onProgress,
    CancelToken? cancelToken,
  }) async {
    downloadedUrl = url;
    downloadedSavePath = savePath;
    onProgress(500, 1000);
    if (downloadCompleter != null) {
      await downloadCompleter!.future;
    }
    onProgress(1000, 1000);
  }
}

class _StubAppUpdaterPlatform implements AppUpdaterPlatform {
  _StubAppUpdaterPlatform({
    this.installOutcome = ApkInstallOutcome.launched,
  });

  ApkInstallOutcome installOutcome;
  final List<String> installedPaths = [];
  final List<String> openedUrls = [];

  @override
  Future<InstalledAppInfo> getInstalledAppInfo() async =>
      const InstalledAppInfo(
        version: '1.0.0',
        buildNumber: 1,
        supportedAbis: ['arm64-v8a'],
      );

  @override
  Future<String?> getUpdateCacheDir() async => '/tmp/app_updates';

  @override
  Future<ApkInstallOutcome> installApk(String filePath) async {
    installedPaths.add(filePath);
    return installOutcome;
  }

  @override
  Future<bool> openUrl(String url) async {
    openedUrls.add(url);
    return true;
  }
}

void main() {
  testWidgets(
      'Unauthenticated fresh launch opens LoginScreen with empty credentials and zero mock data',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          financeApiClientProvider.overrideWithValue(
            FakeFinanceApiClient(seeded: false),
          ),
          authSessionStorageProvider.overrideWithValue(
            InMemoryAuthSessionStorage(),
          ),
        ],
        child: const PersonalFinanceApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('jayden@example.com'), findsNothing);
    expect(find.text('Singapore Trip 2026'), findsNothing);
    expect(find.text('Total Saved'), findsNothing);
  });

  testWidgets(
      'Phone layout renders Monthly View, category drill-down, 4 tabs, Join Group, and Quick Add',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: authenticatedTestOverrides(),
        child: const PersonalFinanceApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Home renders Indigo Pocket Book Monthly View without wallets or transfers
    expect(find.text('Total Saved'), findsOneWidget);
    expect(find.text('Spending by Category'), findsOneWidget);
    expect(find.text('Wallets & Accounts'), findsNothing);
    expect(find.byType(NavigationBar), findsOneWidget);

    // Bottom navigation order: Home (0), Groups (1), Activity (2), Profile (3)
    final navBar = tester.widget<NavigationBar>(find.byType(NavigationBar));
    final navLabels = navBar.destinations
        .map((d) => (d as NavigationDestination).label)
        .toList();
    expect(navLabels, ['Home', 'Groups', 'Activity', 'Profile']);

    // Tap Bills category to verify drill-down sheet shows individual daily item
    await tester.tap(find.text('Bills'));
    await tester.pumpAndSettle();
    expect(find.text('Electricity & water bill'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    // Navigate to Groups tab & test joining via 6-digit invite code
    await tester.tap(find.text('Groups'));
    await tester.pumpAndSettle();
    expect(find.text('Travel & Event Groups'), findsOneWidget);
    expect(find.text('Singapore Trip 2026'), findsOneWidget);
    expect(find.text('Japan Winter Trip'), findsOneWidget);

    await tester.tap(find.text('Join'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '739204');
    await tester.tap(find.text('Join Group'));
    await tester.pumpAndSettle();
    expect(find.text('Bangkok Food Trip'), findsOneWidget);

    // Open Singapore Trip detail and verify invite number & FX summary
    await tester.tap(find.text('Singapore Trip 2026'));
    await tester.pumpAndSettle();
    expect(find.text('Invitation Number'), findsOneWidget);
    expect(find.text('482 910'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    // Navigate to Activity tab (Daily spending only, no transfers)
    await tester.tap(find.text('Activity'));
    await tester.pumpAndSettle();
    expect(find.text('Daily Activity'), findsOneWidget);
    expect(find.text('Transfer'), findsNothing);

    // Open Quick Add Expense bottom sheet from Activity (no transfers or wallet balances)
    await tester.tap(find.byTooltip('Add Expense'));
    await tester.pumpAndSettle();
    expect(find.text('Add Expense'), findsOneWidget);
    expect(find.text('Daily Spending'), findsOneWidget);
    expect(find.text('Travel / Group'), findsOneWidget);
    expect(find.text('Payment Method'), findsOneWidget);
    expect(find.text('Transfer'), findsNothing);
    expect(find.text('Account / Wallet'), findsNothing);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    // Navigate to Profile tab and verify Finance Setup entries (FAB hidden on Profile)
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Finance Setup'), findsOneWidget);
    expect(find.text('Default Monthly Revenue'), findsOneWidget);
    expect(find.text('Spending Categories'), findsOneWidget);
    expect(find.text('Payment Methods'), findsOneWidget);
    expect(find.byTooltip('Add Expense'), findsNothing);
  });

  testWidgets('Tablet viewport renders compact NavigationRail cleanly',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(900, 1024);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: authenticatedTestOverrides(),
        child: const PersonalFinanceApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text('Total Saved'), findsOneWidget);
  });

  testWidgets(
      'Switching language and dark mode in Profile updates UI cleanly',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: authenticatedTestOverrides(),
        child: const PersonalFinanceApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Preferences'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Preferences'), findsOneWidget);

    // Switch Appearance to Dark
    await tester.scrollUntilVisible(
      find.text('Dark'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    // Switch Language to Chinese
    await tester.scrollUntilVisible(
      find.text('中文'),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('中文'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('偏好设置'),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('偏好设置'), findsOneWidget);
    expect(find.text('首页'), findsOneWidget);
    expect(find.text('群组'), findsOneWidget);
    expect(find.text('明细'), findsOneWidget);

    // Switch back to Home tab and verify Chinese Monthly View labels
    await tester.tap(find.text('首页'));
    await tester.pumpAndSettle();
    expect(find.text('本月结余'), findsOneWidget);
    expect(find.text('分类支出统计'), findsOneWidget);
  });

  testWidgets(
      'Accessibility: labeled tap targets and large text scaling pass cleanly',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(390, 844),
          textScaler: TextScaler.linear(1.5),
        ),
        child: ProviderScope(
          overrides: authenticatedTestOverrides(),
          child: const PersonalFinanceApp(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));

    // Check Groups, Manage sheet, Group Detail, Activity, Quick Add, and Profile tabs too
    await tester.tap(find.text('Groups'));
    await tester.pumpAndSettle();
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

    await tester.ensureVisible(find.text('Manage'));
    await tester.tap(find.text('Manage'));
    await tester.pumpAndSettle();
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Singapore Trip 2026'));
    await tester.pumpAndSettle();
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Activity'));
    await tester.pumpAndSettle();
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

    // Check Day/Week/Month stepper accessibility on Activity at 1.5x text scale
    await tester.tap(find.text('Week'));
    await tester.pumpAndSettle();
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await tester.tap(find.text('Month'));
    await tester.pumpAndSettle();

    // Check TransactionDetailScreen accessibility at 1.5x text scale
    await tester.tap(find.text('Chicken rice & iced tea'));
    await tester.pumpAndSettle();
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Add Expense'));
    await tester.pumpAndSettle();
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await tester.tap(find.byKey(const ValueKey('quick_add_category_field')));
    await tester.pumpAndSettle();
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await tester.tap(find.byTooltip('Close').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

    handle.dispose();
  });

  testWidgets(
      'Travel Groups support Latest Updated, Last Opened, Custom Order, and Show/Hide visibility',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: authenticatedTestOverrides(),
        child: const PersonalFinanceApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Open Groups tab
    await tester.tap(find.text('Groups'));
    await tester.pumpAndSettle();

    // Default Latest Updated: Singapore Trip 2026 appears above Japan Winter Trip
    expect(
      tester.getTopLeft(find.text('Singapore Trip 2026')).dy,
      lessThan(tester.getTopLeft(find.text('Japan Winter Trip')).dy),
    );

    // Open Japan Winter Trip (touches it), return, and switch sort to Last Opened
    await tester.tap(find.text('Japan Winter Trip'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    // Open sort dropdown and switch sort to Last Opened
    await tester.tap(find.text('Latest Updated'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Last Opened'));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text('Japan Winter Trip')).dy,
      lessThan(tester.getTopLeft(find.text('Singapore Trip 2026')).dy),
    );

    // Open Manage sheet, reorder Japan Winter Trip up (Custom Order), and hide Singapore Trip 2026
    await tester.ensureVisible(find.text('Manage'));
    await tester.tap(find.text('Manage'));
    await tester.pumpAndSettle();
    expect(find.text('Sort & Visibility'), findsOneWidget);

    await tester.tap(find.byTooltip('Move Japan Winter Trip up'));
    await tester.pumpAndSettle();

    // Hide Singapore Trip 2026 via its visibility switch
    final sgSwitch = find.byKey(const ValueKey('group_visibility_grp_sg'));
    await tester.ensureVisible(sgSwitch);
    await tester.tap(sgSwitch);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    // Singapore Trip 2026 is hidden, Japan Winter Trip remains visible, and Manage badge shows 1 hidden
    expect(find.text('Singapore Trip 2026'), findsNothing);
    expect(find.text('Japan Winter Trip'), findsOneWidget);
    expect(find.text('Manage (1 hidden)'), findsOneWidget);

    // Hide the remaining group to verify filtered empty state & one-tap Show All recovery
    await tester.ensureVisible(find.text('Manage (1 hidden)'));
    await tester.tap(find.text('Manage (1 hidden)'));
    await tester.pumpAndSettle();

    final jpSwitch = find.byKey(const ValueKey('group_visibility_grp_japan'));
    await tester.ensureVisible(jpSwitch);
    await tester.tap(jpSwitch);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    expect(find.text('No matching groups shown'), findsOneWidget);

    await tester.tap(find.text('Show All Groups'));
    await tester.pumpAndSettle();

    // Both groups are visible again and Custom Order keeps Japan Winter Trip above Singapore Trip 2026
    expect(find.text('Japan Winter Trip'), findsOneWidget);
    expect(find.text('Singapore Trip 2026'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Japan Winter Trip')).dy,
      lessThan(tester.getTopLeft(find.text('Singapore Trip 2026')).dy),
    );
  });

  testWidgets(
      'Travel Groups can be edited and deleted from card menu and Group Detail without affecting Daily Spending',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: authenticatedTestOverrides(),
        child: const PersonalFinanceApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Verify initial Daily Monthly Total Saved before editing/deleting groups
    expect(find.text('RM 5,173.00'), findsOneWidget);

    await tester.tap(find.text('Groups'));
    await tester.pumpAndSettle();

    // Edit Japan Winter Trip from the card overflow menu
    await tester.tap(find.byTooltip('More options for Japan Winter Trip'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();

    expect(find.text('Edit Travel / Event Group'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Group Name'),
      'Kyoto Sakura 2026',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Starting Budget'),
      '200000',
    );
    await tester.tap(find.text('Update Group'));
    await tester.pumpAndSettle();

    expect(find.text('Kyoto Sakura 2026'), findsOneWidget);
    expect(find.text('Japan Winter Trip'), findsNothing);

    // Open Kyoto Sakura 2026 detail and delete it from the Detail header menu
    await tester.tap(find.text('Kyoto Sakura 2026'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('More options for Kyoto Sakura 2026'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Delete "Kyoto Sakura 2026"?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    // Returned to Groups list and Kyoto Sakura 2026 is gone
    expect(find.text('Travel & Event Groups'), findsOneWidget);
    expect(find.text('Kyoto Sakura 2026'), findsNothing);
    expect(find.text('Singapore Trip 2026'), findsOneWidget);

    // Daily Spending & Monthly View Total Saved remains strictly unchanged
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.text('RM 5,173.00'), findsOneWidget);
  });

  testWidgets(
      'Tapping an expense opens Expense Details first, with Edit and Delete inside Detail',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: authenticatedTestOverrides(),
        child: const PersonalFinanceApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Open Activity tab and tap an expense -> opens Detail (NOT Edit Expense)
    await tester.tap(find.text('Activity'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chicken rice & iced tea'));
    await tester.pumpAndSettle();

    expect(find.text('Expense Details'), findsOneWidget);
    expect(find.text('Edit Expense'), findsNothing);
    expect(find.widgetWithText(FilledButton, 'Edit'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Delete'), findsOneWidget);

    // Edit from inside Expense Details and verify Detail updates live
    await tester.tap(find.widgetWithText(FilledButton, 'Edit'));
    await tester.pumpAndSettle();
    expect(find.text('Edit Expense'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('quick_add_title_field')),
      'Hainanese chicken rice',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Note (optional)'),
      'Extra roasted chicken',
    );
    await tester.ensureVisible(find.text('Update Expense'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Update Expense'));
    await tester.pumpAndSettle();

    expect(find.text('Expense Details'), findsOneWidget);
    expect(find.text('Hainanese chicken rice'), findsOneWidget);
    expect(find.text('Extra roasted chicken'), findsOneWidget);

    // Delete from inside Expense Details and verify navigation back to Activity
    final deleteBtn = find.widgetWithText(FilledButton, 'Delete');
    await tester.ensureVisible(deleteBtn);
    await tester.tap(deleteBtn);
    await tester.pumpAndSettle();
    expect(find.text('Delete expense?'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Delete').last);
    await tester.pumpAndSettle();

    expect(find.text('Daily Activity'), findsOneWidget);
    expect(find.text('Hainanese chicken rice'), findsNothing);

    // Also verify tapping a foreign-currency Travel Group expense opens Detail with FX info
    await tester.tap(find.text('Groups'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Singapore Trip 2026'));
    await tester.pumpAndSettle();
    final groupTx = find.text('Chilli crab dinner at Marina Bay');
    await tester.scrollUntilVisible(
      groupTx,
      250,
      scrollable: find
          .byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          )
          .first,
    );
    await tester.pumpAndSettle();
    await tester.tap(groupTx);
    await tester.pumpAndSettle();

    expect(find.text('Expense Details'), findsOneWidget);
    expect(find.text('Locked Exchange Rate'), findsOneWidget);
    expect(find.text('Home Currency Equivalent'), findsOneWidget);
    expect(find.text('Singapore Trip 2026'), findsOneWidget);
  });

  testWidgets(
      'Quick Add uses compact searchable Category and Payment Method option fields',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: authenticatedTestOverrides(),
        child: const PersonalFinanceApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Open Quick Add Expense sheet
    await tester.tap(find.byTooltip('Add Expense'));
    await tester.pumpAndSettle();

    // Compact option fields are present (no ChoiceChip wall inside Quick Add)
    expect(
      find.byKey(const ValueKey('quick_add_category_field')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('quick_add_payment_field')),
      findsOneWidget,
    );
    expect(find.byType(ChoiceChip), findsNothing);

    // Search and select Category: "Bills"
    await tester.tap(find.byKey(const ValueKey('quick_add_category_field')));
    await tester.pumpAndSettle();
    expect(find.text('Select Category'), findsOneWidget);

    await tester.enterText(find.byType(TextField).last, 'zzzz');
    await tester.pumpAndSettle();
    expect(find.text('No matching options found'), findsOneWidget);

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Bill');
    await tester.pumpAndSettle();
    expect(find.text('Bills'), findsWidgets);
    await tester.tap(find.widgetWithText(ListTile, 'Bills'));
    await tester.pumpAndSettle();

    // Search and select Payment Method: "TNG"
    await tester.tap(find.byKey(const ValueKey('quick_add_payment_field')));
    await tester.pumpAndSettle();
    expect(find.text('Select Payment Method'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, 'TNG');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'TNG'));
    await tester.pumpAndSettle();

    // Save Expense button is directly visible without scrolling past chip walls
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Amount'),
      '25.00',
    );
    await tester.enterText(
      find.byKey(const ValueKey('quick_add_title_field')),
      'Water filter cartridge',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Note (optional)'),
      'Kitchen sink replacement',
    );
    await tester.ensureVisible(find.text('Save Expense'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Expense'));
    await tester.pumpAndSettle();

    // Verify saved expense appears in Daily Activity under Bills + TNG
    await tester.tap(find.text('Activity'));
    await tester.pumpAndSettle();
    expect(find.text('Water filter cartridge'), findsOneWidget);
  });

  testWidgets(
      'Home stays clean Monthly View while Daily Activity supports Day, Week, Month, and Range',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: authenticatedTestOverrides(),
        child: const PersonalFinanceApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Home renders clean Monthly View without the Day/Week/Range segmented bar
    expect(find.text('Total Saved'), findsOneWidget);
    expect(find.text('RM 5,173.00'), findsOneWidget);
    expect(find.text('Week'), findsNothing);
    expect(find.text('Range'), findsNothing);

    // Open Daily Activity tab -> defaults to Month (no All chip), shows Month, Day, Week, Range + stepper
    await tester.tap(find.text('Activity'));
    await tester.pumpAndSettle();
    expect(find.text('All'), findsNothing);
    expect(find.text('Month'), findsOneWidget);
    expect(find.text('Day'), findsOneWidget);
    expect(find.text('Week'), findsOneWidget);
    expect(find.text('Range'), findsOneWidget);
    expect(find.byTooltip('Previous period'), findsOneWidget);

    // Tap Day -> shows only today's RM 18.50 item & interactive date stepper
    await tester.tap(find.text('Day'));
    await tester.pumpAndSettle();
    expect(find.text('Chicken rice & iced tea'), findsOneWidget);
    expect(find.text('Dinner with colleagues'), findsNothing);
    expect(find.text('RM 18.50'), findsOneWidget);

    // Step backward 1 day -> shows yesterday's items
    await tester.tap(find.byTooltip('Previous period'));
    await tester.pumpAndSettle();
    expect(find.text('Dinner with colleagues'), findsOneWidget);
    expect(find.text('Chicken rice & iced tea'), findsNothing);

    // Tap Week -> shows the Monday..Sunday week containing the anchored date (yesterday)
    await tester.tap(find.text('Week'));
    await tester.pumpAndSettle();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final anchorDate = today.subtract(const Duration(days: 1));
    final weekStart = anchorDate.subtract(Duration(days: anchorDate.weekday - 1));
    final weekEnd = weekStart.add(const Duration(days: 6));
    final seededByDaysAgo = <int, double>{
      0: 18.50,
      1: 42.00 + 149.00,
      2: 120.00,
      3: 85.50,
      4: 32.00,
      5: 180.00,
    };
    final expectedWeekTotal = seededByDaysAgo.entries.where((e) {
      final d = FakeFinanceApiClient.seededExpenseDate(today, e.key);
      return !d.isBefore(weekStart) && !d.isAfter(weekEnd);
    }).fold<double>(0, (sum, e) => sum + e.value);
    expect(
      find.text('RM ${expectedWeekTotal.toStringAsFixed(2)}'),
      findsOneWidget,
    );

    // Tap Month -> shows anchored month's daily items
    await tester.tap(find.text('Month'));
    await tester.pumpAndSettle();
    final expectedMonthTotal = seededByDaysAgo.entries.where((e) {
      final d = FakeFinanceApiClient.seededExpenseDate(today, e.key);
      return d.year == anchorDate.year && d.month == anchorDate.month;
    }).fold<double>(0, (sum, e) => sum + e.value);
    expect(
      find.text('RM ${expectedMonthTotal.toStringAsFixed(2)}'),
      findsOneWidget,
    );
    expect(find.byTooltip('Previous period'), findsOneWidget);
  });

  testWidgets('Sign Out opens Login screen showing bundled app icon asset',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final fakeApi = FakeFinanceApiClient();
    await tester.pumpWidget(
      ProviderScope(
        overrides: authenticatedTestOverrides(api: fakeApi),
        child: const PersonalFinanceApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    final signOutBtn = find.text('Sign Out');
    await tester.scrollUntilVisible(
      signOutBtn,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(signOutBtn);
    await tester.pumpAndSettle();

    expect(fakeApi.logoutCalls, 1);
    expect(find.text('Welcome back'), findsOneWidget);
    final images = tester.widgetList<Image>(find.byType(Image)).toList();
    expect(
      images.any(
        (img) =>
            img.image is AssetImage &&
            (img.image as AssetImage).assetName == 'assets/icon/app_icon.png',
      ),
      isTrue,
    );
  });

  testWidgets(
      'Profile Check for Updates confirms when no newer GitHub release is published',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: authenticatedTestOverrides(
          extra: [
            appUpdaterPlatformProvider.overrideWithValue(
              _StubAppUpdaterPlatform(),
            ),
            // Simulates GitHub 404 (no release published yet) -> treated cleanly as up to date.
            appUpdateCheckerProvider.overrideWithValue(
              _StubAppUpdateChecker(null),
            ),
          ],
        ),
        child: const PersonalFinanceApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    final updateTile = find.byKey(const ValueKey('check_for_updates_tile'));
    await tester.scrollUntilVisible(
      updateTile,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(find.text('Check for Updates'), findsOneWidget);
    expect(find.text('Version 1.0.0 (1)'), findsOneWidget);
    expect(find.text('Check'), findsOneWidget);

    await tester.tap(updateTile);
    await tester.pumpAndSettle();

    expect(find.text('Latest version · v1.0.0'), findsOneWidget);
    expect(find.text('Latest'), findsOneWidget);
    expect(
      find.text('You are already on the latest version (v1.0.0).'),
      findsOneWidget,
    );
  });

  testWidgets(
      'Profile Check for Updates downloads APK with progress and opens Android installer',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final downloadGate = Completer<void>();
    final stubChecker = _StubAppUpdateChecker(
      const AppUpdateCheckResponse(
        latestVersion: '1.1.0',
        releaseNotes: 'Performance improvements and bug fixes.',
        apkDownloadUrl:
            'https://github.com/FooSzeJie/fund_tracking_mb/releases/download/v1.1.0/app-release.apk',
        apkFileName: 'app-release.apk',
        apkSizeBytes: 23592960, // 22.5 MB
        releasePageUrl:
            'https://github.com/FooSzeJie/fund_tracking_mb/releases/tag/v1.1.0',
      ),
      downloadCompleter: downloadGate,
    );
    final stubPlatform = _StubAppUpdaterPlatform(
      installOutcome: ApkInstallOutcome.permissionRequired,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: authenticatedTestOverrides(
          extra: [
            appUpdaterPlatformProvider.overrideWithValue(stubPlatform),
            appUpdateCheckerProvider.overrideWithValue(stubChecker),
          ],
        ),
        child: const PersonalFinanceApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    final updateTile = find.byKey(const ValueKey('check_for_updates_tile'));
    await tester.scrollUntilVisible(
      updateTile,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    // Tap Check -> shows Update Available dialog with release notes & APK size
    await tester.tap(updateTile);
    await tester.pumpAndSettle();

    expect(find.text('Update Available'), findsOneWidget);
    expect(find.text('Download size: 22.5 MB'), findsOneWidget);
    expect(
      find.text('Performance improvements and bug fixes.'),
      findsOneWidget,
    );

    // Tap Download & Install -> shows live progress bar at 50%
    await tester.tap(find.text('Download & Install'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(
      find.byKey(const ValueKey('update_download_progress')),
      findsOneWidget,
    );
    expect(find.text('Downloading v1.1.0 · 50%'), findsOneWidget);

    // Complete download -> first attempt requests unknown-sources permission
    downloadGate.complete();
    await tester.pumpAndSettle();

    expect(stubPlatform.installedPaths.length, 1);
    expect(
      find.text('Allow installing updates in Settings, then tap Install'),
      findsOneWidget,
    );
    expect(find.text('Install'), findsOneWidget);

    // After user grants permission and taps Install -> launches installer cleanly
    stubPlatform.installOutcome = ApkInstallOutcome.launched;
    await tester.tap(updateTile);
    await tester.pumpAndSettle();

    expect(stubPlatform.installedPaths.length, 2);
    expect(find.text('v1.1.0 downloaded · Tap to install'), findsOneWidget);
  });

  testWidgets(
      'Login and preferences persist across a full cold restart, and Sign Out clears session',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final storage = InMemoryAuthSessionStorage();
    final fakeApi = FakeFinanceApiClient();

    // 1. Fresh launch with empty storage -> opens directly on LoginScreen
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          financeApiClientProvider.overrideWithValue(fakeApi),
          authSessionStorageProvider.overrideWithValue(storage),
          appBootstrapDataProvider.overrideWithValue(
            AppBootstrapData(
              session: await storage.loadSession(),
              preferences: await storage.loadPreferences(),
            ),
          ),
        ],
        child: const PersonalFinanceApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);

    // Invalid credentials show backend error and stay on LoginScreen
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'alex@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'wrongpass',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
    await tester.pumpAndSettle();
    expect(find.text('Invalid email or password'), findsOneWidget);
    expect(find.text('Welcome back'), findsOneWidget);

    // Sign in with valid credentials
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'Password123!',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
    await tester.pumpAndSettle();
    expect(find.text('Hi, Alex'), findsOneWidget);

    // Switch Language to Chinese so we verify preferences survive restart too
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('中文'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('中文'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('偏好设置'),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('偏好设置'), findsOneWidget);

    // 2. Simulate full app close & cold restart reading back from storage
    final reloadedSession = await storage.loadSession();
    final reloadedPrefs = await storage.loadPreferences();
    expect(reloadedSession?.isAuthenticated, isTrue);
    expect(reloadedSession?.userEmail, 'alex@example.com');
    expect(reloadedSession?.accessToken, 'fake-access-token');
    expect(reloadedSession?.refreshToken, 'fake-refresh-token');
    expect(reloadedPrefs.localeCode, 'zh');

    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          financeApiClientProvider.overrideWithValue(fakeApi),
          authSessionStorageProvider.overrideWithValue(storage),
          appBootstrapDataProvider.overrideWithValue(
            AppBootstrapData(
              session: reloadedSession,
              preferences: reloadedPrefs,
            ),
          ),
        ],
        child: const PersonalFinanceApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Stays logged in on Home with Alex's name and Chinese locale intact
    expect(find.text('你好，Alex'), findsOneWidget);
    expect(find.text('本月结余'), findsOneWidget);

    // 3. Sign Out -> clears persisted session -> cold restart lands on Login
    await tester.tap(find.text('我的'));
    await tester.pumpAndSettle();
    final signOutZh = find.text('退出登录');
    await tester.scrollUntilVisible(
      signOutZh,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(signOutZh);
    await tester.pumpAndSettle();
    expect(find.text('欢迎回来'), findsOneWidget);

    final clearedSession = await storage.loadSession();
    expect(clearedSession, isNull);

    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          financeApiClientProvider.overrideWithValue(fakeApi),
          authSessionStorageProvider.overrideWithValue(storage),
          appBootstrapDataProvider.overrideWithValue(
            AppBootstrapData(
              session: clearedSession,
              preferences: await storage.loadPreferences(),
            ),
          ),
        ],
        child: const PersonalFinanceApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('欢迎回来'), findsOneWidget);
  });

  test('AppEnv parses dev and prod flavors with mocks disabled and Dio client',
      () {
    final devEnv = AppEnv.parse(
      envName: 'dev',
      apiBaseUrl: 'http://10.0.2.2:8080/api/v1/',
    );
    expect(devEnv.flavor, AppFlavor.dev);
    expect(devEnv.isDev, isTrue);
    expect(devEnv.isProd, isFalse);
    expect(devEnv.label, 'DEV');
    expect(devEnv.apiBaseUrl, 'http://10.0.2.2:8080/api/v1');
    expect(devEnv.apiKey, 'pft_mb_dev_local_2026_key');
    expect(devEnv.enableLogging, isTrue);
    expect(devEnv.useMockData, isFalse);

    final prodEnv = AppEnv.parse(
      envName: 'prod',
      apiBaseUrl: 'https://api.example.com/api/v1/',
      apiKey: 'pft_mb_prod_custom_key_1234',
    );
    expect(prodEnv.flavor, AppFlavor.prod);
    expect(prodEnv.isProd, isTrue);
    expect(prodEnv.isDev, isFalse);
    expect(prodEnv.label, 'PROD');
    expect(prodEnv.apiBaseUrl, 'https://api.example.com/api/v1');
    expect(prodEnv.apiKey, 'pft_mb_prod_custom_key_1234');
    expect(prodEnv.enableLogging, isFalse);
    expect(prodEnv.useMockData, isFalse);

    final prodEnvNoKey = AppEnv.parse(
      envName: 'prod',
      apiBaseUrl: 'https://api.example.com/api/v1/',
    );
    expect(prodEnvNoKey.apiKey, isEmpty);

    final devContainer = ProviderContainer(
      overrides: [appEnvProvider.overrideWithValue(devEnv)],
    );
    addTearDown(devContainer.dispose);
    final devDio = devContainer.read(apiDioProvider);
    expect(devDio.options.baseUrl, 'http://10.0.2.2:8080/api/v1');
    expect(devDio.options.headers['X-API-Key'], 'pft_mb_dev_local_2026_key');
    expect(devDio.interceptors.any((i) => i is LogInterceptor), isTrue);

    final prodContainer = ProviderContainer(
      overrides: [appEnvProvider.overrideWithValue(prodEnv)],
    );
    addTearDown(prodContainer.dispose);
    final prodDio = prodContainer.read(apiDioProvider);
    expect(prodDio.options.baseUrl, 'https://api.example.com/api/v1');
    expect(prodDio.options.headers['X-API-Key'], 'pft_mb_prod_custom_key_1234');
    expect(prodDio.interceptors.any((i) => i is LogInterceptor), isFalse);
  });

  test('ApiException parses Spring Boot RFC 7807 ProblemDetail errors', () {
    final req = RequestOptions(path: '/expenses');
    final dioError = DioException(
      requestOptions: req,
      type: DioExceptionType.badResponse,
      response: Response<Map<String, dynamic>>(
        requestOptions: req,
        statusCode: 400,
        data: {
          'title': 'Validation Failed',
          'status': 400,
          'detail': 'One or more fields are invalid.',
          'errors': {'amount': 'must be greater than 0'},
        },
      ),
    );

    final parsed = ApiException.fromDio(dioError);
    expect(parsed.statusCode, 400);
    expect(parsed.message, 'must be greater than 0');
    expect(parsed.fieldErrors['amount'], 'must be greater than 0');

    final conflictError = DioException(
      requestOptions: req,
      type: DioExceptionType.badResponse,
      response: Response<Map<String, dynamic>>(
        requestOptions: req,
        statusCode: 409,
        data: {
          'title': 'Conflict',
          'status': 409,
          'detail': 'An account with this email already exists.',
        },
      ),
    );
    final parsedConflict = ApiException.fromDio(conflictError);
    expect(parsedConflict.isConflict, isTrue);
    expect(parsedConflict.message, 'An account with this email already exists.');
  });

  testWidgets('Profile shows DEV badge only in dev flavor and hides it in prod',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    // Dev flavor shows quiet DEV indicator on App section header
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: authenticatedTestOverrides(
          extra: [
            appEnvProvider.overrideWithValue(AppEnv.parse(envName: 'dev')),
          ],
        ),
        child: const PersonalFinanceApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('check_for_updates_tile')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('DEV'), findsOneWidget);

    // Prod flavor hides DEV indicator completely
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: authenticatedTestOverrides(
          extra: [
            appEnvProvider.overrideWithValue(AppEnv.parse(envName: 'prod')),
          ],
        ),
        child: const PersonalFinanceApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('check_for_updates_tile')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('DEV'), findsNothing);
  });

  test('CurrencyFormatter dynamically merges new backend currencies and formats symbols',
      () {
    final merged = CurrencyFormatter.mergeCurrencies(
      ['MYR', 'USD', 'SGD', 'AUD', 'KRW', 'TWD'],
    );
    expect(merged, ['MYR', 'USD', 'SGD', 'AUD', 'KRW', 'TWD']);
    expect(CurrencyFormatter.format(50.0, 'AUD'), 'A\$50.00');
    expect(CurrencyFormatter.format(12000.0, 'KRW'), '₩12,000');
  });

  testWidgets(
      'Forgot password by email flow sends 6-digit code, validates reset, and returns to login',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final fakeApi = FakeFinanceApiClient(seeded: false);
    final storage = InMemoryAuthSessionStorage();

    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          financeApiClientProvider.overrideWithValue(fakeApi),
          authSessionStorageProvider.overrideWithValue(storage),
        ],
        child: const PersonalFinanceApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Enter email on LoginScreen and tap Forgot password?
    final loginEmailField = find.widgetWithText(TextFormField, 'Email');
    await tester.enterText(loginEmailField, 'jayden@example.com');
    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();

    // Arrives at ForgotPasswordScreen with email prefilled
    expect(find.text('Reset password'), findsOneWidget);
    expect(find.text('jayden@example.com'), findsOneWidget);

    // Request 6-digit verification code
    await tester.tap(find.text('Send Verification Code'));
    await tester.pumpAndSettle();

    expect(find.text('Verify and set new password'), findsOneWidget);
    expect(
      find.textContaining('Verification code sent to jayden@example.com'),
      findsOneWidget,
    );
    expect(find.textContaining('Resend code in'), findsOneWidget);

    // Mismatched confirm password is caught by client validation
    await tester.enterText(
      find.widgetWithText(TextFormField, '6-Digit Verification Code'),
      '999999',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'New Password'),
      'newsecret99',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Confirm New Password'),
      'mismatch99',
    );
    await tester.tap(find.text('Reset Password'));
    await tester.pumpAndSettle();
    expect(find.text('Passwords do not match'), findsOneWidget);

    // Wrong 6-digit code returns API error and stays on verification step
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Confirm New Password'),
      'newsecret99',
    );
    await tester.tap(find.text('Reset Password'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Invalid verification code'),
      findsOneWidget,
    );
    expect(find.text('Verify and set new password'), findsOneWidget);

    // Correct 6-digit code resets password and routes back to LoginScreen
    await tester.enterText(
      find.widgetWithText(TextFormField, '6-Digit Verification Code'),
      fakeApi.lastIssuedResetCode,
    );
    await tester.tap(find.text('Reset Password'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('jayden@example.com'), findsOneWidget);

    // Sign in with the new password succeeds
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'newsecret99',
    );
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    expect(find.text('Hi, Jayden'), findsOneWidget);
  });

  testWidgets(
      'Travel groups allow optional zero budget via switch or 0 input and show Total Spent cleanly',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final fakeApi = FakeFinanceApiClient();
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: authenticatedTestOverrides(api: fakeApi),
        child: const PersonalFinanceApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Navigate to Groups tab
    await tester.tap(find.text('Groups'));
    await tester.pumpAndSettle();

    // 1) Create a group with "Set a starting budget" toggled OFF
    await tester.tap(find.text('New'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Group Name'),
      'Open Guangzhou Trip',
    );
    await tester.tap(find.byKey(const ValueKey('group_set_budget_switch')));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextFormField, 'Starting Budget'), findsNothing);

    await tester.tap(find.text('Create Group'));
    await tester.pumpAndSettle();

    // Card renders Total Spent + No budget badge (no Over Budget alarm)
    expect(find.text('Open Guangzhou Trip'), findsOneWidget);
    expect(find.text('No budget'), findsOneWidget);

    // Open Group Detail -> shows Total Spent + No budget pill
    await tester.tap(find.text('Open Guangzhou Trip'));
    await tester.pumpAndSettle();
    expect(find.text('Total Spent'), findsOneWidget);
    expect(find.text('No budget'), findsOneWidget);
    expect(find.text('Starting Budget'), findsNothing);

    // Edit group later to enable a budget of 1500
    await tester.tap(find.byTooltip('More options for Open Guangzhou Trip'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();

    // Budget switch starts OFF because budgetAmount == 0; turn ON and enter 1500
    await tester.tap(find.byKey(const ValueKey('group_set_budget_switch')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Starting Budget'),
      '1500',
    );
    await tester.tap(find.text('Update Group'));
    await tester.pumpAndSettle();

    expect(find.text('Remaining Money'), findsOneWidget);
    expect(find.text('Starting Budget'), findsOneWidget);
    expect(find.text('No budget'), findsNothing);

    // Return to Groups and verify entering 0 directly also works
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('New'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Group Name'),
      'Zero Input Trip',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Starting Budget'),
      '0',
    );
    await tester.tap(find.text('Create Group'));
    await tester.pumpAndSettle();

    expect(find.text('Zero Input Trip'), findsOneWidget);
    expect(find.text('No budget'), findsOneWidget);
  });

  testWidgets(
      'Home month picker, Back to Current Month pill, searchable currency picker, and duplicate register alert work',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    // 1) Duplicate email registration shows inline + top alert message
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          financeApiClientProvider.overrideWithValue(
            FakeFinanceApiClient(seeded: false),
          ),
          authSessionStorageProvider.overrideWithValue(
            InMemoryAuthSessionStorage(),
          ),
        ],
        child: const PersonalFinanceApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Full Name'),
      'Jayden',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'existing@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'secret123',
    );
    await tester.tap(find.text('Create Account'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('already exists'),
      findsWidgets,
    );

    // 2) Authenticated Home month highlight + quick picker + searchable currency picker in Profile
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: authenticatedTestOverrides(),
        child: const PersonalFinanceApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Shift back a month -> shows past-month highlight & Current jump button
    await tester.tap(find.byTooltip('Previous month'));
    await tester.pumpAndSettle();
    expect(find.text('Viewing past month'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('home_back_to_current_month_btn')),
      findsOneWidget,
    );

    // Open Month & Year Picker and jump back to Current Month
    await tester.tap(find.byKey(const ValueKey('home_month_picker_btn')));
    await tester.pumpAndSettle();
    expect(find.text('Select Month'), findsOneWidget);
    await tester.tap(find.text('Back to Current Month'));
    await tester.pumpAndSettle();
    expect(find.text('Viewing past month'), findsNothing);

    // Profile -> Searchable Base Currency picker
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('settings_base_currency_picker')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('settings_base_currency_picker')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Search currency code or name...'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Japanese');
    await tester.pumpAndSettle();
    expect(find.text('JPY · Japanese Yen'), findsOneWidget);
    await tester.tap(find.text('JPY · Japanese Yen'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('settings_base_currency_picker')),
        matching: find.text('JPY'),
      ),
      findsOneWidget,
    );
  });

  testWidgets(
      'Daily Activity supports multi-select categories, payment methods, and 25-item pagination',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final fakeApi = FakeFinanceApiClient();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    // Add 26 extra daily expenses on today (on top of today's 1 seeded item = 27 today)
    for (var i = 1; i <= 26; i++) {
      await fakeApi.createExpense(
        usageMode: 'DAILY',
        categoryId: i.isEven ? 'sys-cat-game' : 'sys-cat-bills',
        paymentMethodId: i.isEven ? 'sys-pm-cash' : 'sys-pm-tng',
        amount: 10.0 + i,
        currency: 'MYR',
        expenseDate: today,
        title: 'Extra Daily Item $i',
        note: '',
      );
    }

    await tester.pumpWidget(
      ProviderScope(
        overrides: authenticatedTestOverrides(api: fakeApi),
        child: const PersonalFinanceApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Activity'));
    await tester.pumpAndSettle();

    // Defaults to Day (today only) and capped at 25 items initially
    expect(find.text('Dinner with colleagues'), findsNothing);
    expect(find.text('Chicken rice & iced tea'), findsNothing);

    // Scrolling down the vertical Activity ListView auto-extends pagination (+25)
    final activityListScrollable = find.byWidgetPredicate(
      (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
    );
    await tester.scrollUntilVisible(
      find.text('Showing 27 of 27'),
      300,
      scrollable: activityListScrollable.first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Showing 27 of 27'), findsOneWidget);
    expect(find.byKey(const ValueKey('activity_load_more_btn')), findsNothing);

    // Multi-select Category filter: Bills + Game together
    await tester.tap(find.byKey(const ValueKey('activity_category_filter_chip')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Bills'));
    await tester.tap(find.widgetWithText(ListTile, 'Game'));
    await tester.pumpAndSettle();
    expect(find.text('Apply (2)'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('multi_picker_apply_btn')));
    await tester.pumpAndSettle();

    expect(find.text('2 Categories'), findsOneWidget);
    expect(find.text('Chicken rice & iced tea'), findsNothing);
    expect(find.text('Extra Daily Item 26'), findsOneWidget);
    expect(find.text('Extra Daily Item 25'), findsOneWidget);

    // Multi-select Payment Method filter: Cash + TNG together
    await tester.tap(find.byKey(const ValueKey('activity_payment_filter_chip')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Cash'));
    await tester.tap(find.widgetWithText(ListTile, 'TNG'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('multi_picker_apply_btn')));
    await tester.pumpAndSettle();

    expect(find.text('2 Payments'), findsOneWidget);
    expect(find.text('Extra Daily Item 26'), findsOneWidget);
    expect(find.text('Extra Daily Item 25'), findsOneWidget);
    // Credit Card game purchase should be filtered out
    expect(find.text('Steam winter sale bundle'), findsNothing);
  });

  testWidgets(
      'Travel Group supports custom home currency and Activity-style filters with 25-item pagination',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final fakeApi = FakeFinanceApiClient();
    final createdGroup = await fakeApi.createGroup(
      name: 'Singapore Work Trip',
      description: 'Compare against USD',
      mode: 'PERSONAL',
      currency: 'SGD',
      homeCurrency: 'USD',
      budgetAmount: 500,
    );
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    for (var i = 1; i <= 28; i++) {
      await fakeApi.createExpense(
        usageMode: 'GROUP',
        groupId: createdGroup.id,
        categoryId: i.isEven ? 'sys-cat-game' : 'sys-cat-fnb',
        paymentMethodId: i.isEven ? 'sys-pm-cash' : 'sys-pm-tng',
        amount: 15.0 + i,
        currency: 'SGD',
        expenseDate: today,
        title: 'Trip Expense $i',
        note: '',
      );
    }

    await tester.pumpWidget(
      ProviderScope(
        overrides: authenticatedTestOverrides(api: fakeApi),
        child: const PersonalFinanceApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Groups'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Singapore Work Trip'));
    await tester.pumpAndSettle();

    // Header shows custom home currency (USD) instead of profile MYR
    expect(find.text('Home Currency (USD)'), findsOneWidget);

    // Initially capped at 25 items (Trip Expense 1..3 are on page 2)
    expect(find.text('Trip Expense 1'), findsNothing);

    // Scrolling down auto-extends pagination to show all 28 items
    final groupScrollable = find.byWidgetPredicate(
      (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
    );
    await tester.scrollUntilVisible(
      find.text('Showing 28 of 28'),
      350,
      scrollable: groupScrollable.first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Showing 28 of 28'), findsOneWidget);

    // Scroll back up to filter chips and test multi-select category filter
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('group_category_filter_chip')),
      -350,
      scrollable: groupScrollable.first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('group_category_filter_chip')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Game'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('multi_picker_apply_btn')));
    await tester.pumpAndSettle();

    expect(find.text('Trip Expense 28'), findsOneWidget);
    expect(find.text('Trip Expense 27'), findsNothing);
    await tester.scrollUntilVisible(
      find.text('Group Expenses (14)'),
      -250,
      scrollable: groupScrollable.first,
    );
    expect(find.text('Group Expenses (14)'), findsOneWidget);
  });

  testWidgets(
      'Home spending warning turns allocation bar red and Fixed Monthly Spending auto-adds to Daily',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final fakeApi = FakeFinanceApiClient();
    await tester.pumpWidget(
      ProviderScope(
        overrides: authenticatedTestOverrides(api: fakeApi),
        child: const PersonalFinanceApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Initially normal allocation strip (warning off)
    expect(
      find.byKey(const ValueKey('allocation_strip_normal')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('home_spending_warning_badge')),
      findsNothing,
    );

    // Open Profile -> Spending Warning Alert -> set Fixed Amount RM 500 (seeded spending is RM 627)
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('settings_spending_warning_tile')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fixed Amount'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('spending_warning_value_field')),
      '500',
    );
    await tester.tap(find.byKey(const ValueKey('spending_warning_save_btn')));
    await tester.pumpAndSettle();

    // Return to Home -> allocation bar is red & warning badge is visible
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('allocation_strip_warning_red')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('home_spending_warning_badge')),
      findsOneWidget,
    );

    // Open Profile -> Fixed Monthly Spending -> add "Mobile Fee" RM 80
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('settings_fixed_expenses_tile')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('add_fixed_expense_fab')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mobile Fee'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('fixed_expense_amount_field')),
      '80',
    );
    await tester.tap(find.byKey(const ValueKey('fixed_expense_save_btn')));
    await tester.pumpAndSettle();

    expect(find.text('Mobile Fee'), findsOneWidget);
    expect(find.text('RM 80.00'), findsWidgets);

    // Navigate back to Activity -> switch to Month -> auto-applied Mobile Fee (Day 1) appears!
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Activity'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Month'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Mobile Fee'),
      250,
      scrollable: find
          .byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          )
          .first,
    );
    expect(find.text('Mobile Fee'), findsOneWidget);
  });

  testWidgets(
      'Extra income (part-time/freelance) adds into Monthly Revenue, Home Revenue sheet, and Daily Activity',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final fakeApi = FakeFinanceApiClient();
    await tester.pumpWidget(
      ProviderScope(
        overrides: authenticatedTestOverrides(api: fakeApi),
        child: const PersonalFinanceApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Baseline seeded Home: Base Revenue RM 5,800.00, Spending RM 627.00, Saved RM 5,173.00
    expect(find.text('RM 5,800.00'), findsOneWidget);
    expect(find.text('RM 5,173.00'), findsOneWidget);
    expect(find.byKey(const ValueKey('home_extra_income_tag')), findsNothing);

    // 1. Add a Freelance income (RM 750.00) via Quick Add (+) -> Income
    await tester.tap(find.byTooltip('Add Expense'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('quick_add_kind_toggle')), findsOneWidget);
    await tester.tap(find.text('Income'));
    await tester.pumpAndSettle();

    // Tap Freelance quick preset chip, enter amount & custom title
    await tester.tap(find.text('Freelance'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Amount'),
      '750',
    );
    await tester.enterText(
      find.byKey(const ValueKey('quick_add_title_field')),
      'Weekend UI Freelance',
    );
    await tester.ensureVisible(find.text('Save Income'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Income'));
    await tester.pumpAndSettle();

    // Home Monthly Revenue = 5800 + 750 = 6550; Total Saved = 5173 + 750 = 5923
    expect(find.text('RM 6,550.00'), findsOneWidget);
    expect(find.text('RM 5,923.00'), findsOneWidget);
    expect(find.byKey(const ValueKey('home_extra_income_tag')), findsOneWidget);
    expect(find.text('+RM 750.00 extra'), findsOneWidget);

    // 2. Tap Monthly Revenue card -> shows Base Monthly Revenue (5800.00) + Extra Income (1)
    await tester.tap(find.text('Monthly Revenue'));
    await tester.pumpAndSettle();
    expect(find.text('Base Monthly Revenue'), findsOneWidget);
    expect(find.text('Total Revenue: RM 6,550.00'), findsOneWidget);
    expect(find.text('Extra Income (1)'), findsOneWidget);
    expect(find.text('Weekend UI Freelance'), findsOneWidget);

    // Add a second Part-time income (RM 250.00) directly from the Monthly Revenue sheet
    await tester.ensureVisible(
      find.byKey(const ValueKey('revenue_sheet_add_income_btn')),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('revenue_sheet_add_income_btn')),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Part-time'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('income_amount_field')),
      '250',
    );
    await tester.enterText(
      find.byKey(const ValueKey('income_title_field')),
      'Cafe Shift',
    );
    await tester.ensureVisible(find.byKey(const ValueKey('income_save_btn')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('income_save_btn')));
    await tester.pumpAndSettle();

    // Revenue sheet updates live: Total Revenue = 5800 + 750 + 250 = 6800, Extra Income (2)
    expect(find.text('Total Revenue: RM 6,800.00'), findsOneWidget);
    expect(find.text('Extra Income (2)'), findsOneWidget);
    expect(find.text('Cafe Shift'), findsOneWidget);

    // Set Base Monthly Revenue to 0 (full-time freelancer scenario) and save
    await tester.ensureVisible(
      find.byKey(const ValueKey('revenue_base_amount_field')),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('revenue_base_amount_field')),
      '0',
    );
    await tester.ensureVisible(find.text('Save'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    // Home now reflects RM 1,000.00 revenue (purely from extra income) and RM 373.00 saved
    expect(find.text('RM 1,000.00'), findsOneWidget);
    expect(find.text('RM 373.00'), findsOneWidget);
    expect(find.text('+RM 1,000.00 extra'), findsOneWidget);

    // 3. Daily Activity shows green +RM income entries and supports Income / Expenses filters
    await tester.tap(find.text('Activity'));
    await tester.pumpAndSettle();
    expect(find.text('Weekend UI Freelance'), findsOneWidget);
    expect(find.text('Cafe Shift'), findsOneWidget);
    expect(find.text('Chicken rice & iced tea'), findsOneWidget);

    // Filter to Income only -> hides expense, shows both incomes
    final incomesChip = find.byKey(const ValueKey('activity_type_incomes_chip'));
    await tester.ensureVisible(incomesChip);
    await tester.pumpAndSettle();
    await tester.tap(incomesChip);
    await tester.pumpAndSettle();
    expect(find.text('Weekend UI Freelance'), findsOneWidget);
    expect(find.text('Cafe Shift'), findsOneWidget);
    expect(find.text('Chicken rice & iced tea'), findsNothing);

    // Tap Cafe Shift to edit & delete it
    await tester.tap(find.text('Cafe Shift'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('income_editor_delete_btn')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Cafe Shift'), findsNothing);
    expect(find.text('Weekend UI Freelance'), findsOneWidget);

    // Filter to Expenses only -> hides income, shows expense
    final expensesChip =
        find.byKey(const ValueKey('activity_type_expenses_chip'));
    await tester.ensureVisible(expensesChip);
    await tester.pumpAndSettle();
    await tester.tap(expensesChip);
    await tester.pumpAndSettle();
    expect(find.text('Weekend UI Freelance'), findsNothing);
    expect(find.text('Chicken rice & iced tea'), findsOneWidget);
  });

  testWidgets(
      'Shared group supports Self Pay and Share Pay (equal/custom splits) with accurate settlements & filters',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final fakeApi = FakeFinanceApiClient();
    await tester.pumpWidget(
      ProviderScope(
        overrides: authenticatedTestOverrides(api: fakeApi),
        child: const PersonalFinanceApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Open Groups -> Singapore Trip 2026 (SHARED, 2 members: Alex + Mei Lin, seeded S$145.00 shared)
    await tester.tap(find.text('Groups'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Singapore Trip 2026'));
    await tester.pumpAndSettle();

    // Header shows Shared vs Self Pay breakdown (S$145.00 / S$0.00)
    expect(
      find.byKey(const ValueKey('group_shared_self_breakdown')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('group_suggested_settlements')),
      findsOneWidget,
    );
    expect(find.text('Mei Lin pays Alex (You)'), findsOneWidget);
    expect(find.text('S\$72.50'), findsWidgets);

    // 1. Add a Self Pay expense (S$55.00 "Personal souvenir")
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('group_split_mode_toggle')),
      findsOneWidget,
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Amount'),
      '55',
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey('group_split_mode_toggle')),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey('group_split_mode_toggle')),
        matching: find.text('Self Pay'),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('split_self_pay_hint_box')),
      findsOneWidget,
    );

    await tester.ensureVisible(
      find.byKey(const ValueKey('quick_add_title_field')),
    );
    await tester.enterText(
      find.byKey(const ValueKey('quick_add_title_field')),
      'Personal souvenir',
    );
    await tester.ensureVisible(find.text('Save Expense'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Expense'));
    await tester.pumpAndSettle();

    // Group Total Spent = S$200.00 (Shared: S$145.00, Self: S$55.00); Mei Lin still owes S$72.50
    expect(find.text('S\$200.00'), findsWidgets);
    expect(find.text('S\$55.00'), findsWidgets);
    expect(find.text('S\$72.50'), findsWidgets);

    // 2. Add a Share Pay -> Custom Amounts expense (S$100.00 "Boat cruise": Alex 30, Mei Lin 70)
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Amount'),
      '100',
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey('share_split_method_toggle')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Custom Amounts'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('custom_split_field_user-1')),
      '30',
    );
    await tester.enterText(
      find.byKey(const ValueKey('custom_split_field_user-2')),
      '70',
    );
    await tester.pumpAndSettle();
    expect(find.text('Matched (S\$100.00)'), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(const ValueKey('quick_add_title_field')),
    );
    await tester.enterText(
      find.byKey(const ValueKey('quick_add_title_field')),
      'Boat cruise',
    );
    await tester.ensureVisible(find.text('Save Expense'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Expense'));
    await tester.pumpAndSettle();

    // Group Total Spent = S$300.00 (Shared: S$245.00, Self: S$55.00)
    // Settlement transfer updated: Mei Lin now owes 72.50 + 70.00 = S$142.50
    expect(find.text('S\$300.00'), findsWidgets);
    expect(find.text('S\$245.00'), findsWidgets);
    expect(find.text('S\$142.50'), findsWidgets);

    // Scroll to expense filters and filter by Self Pay -> only Personal souvenir shows
    final groupScrollable = find.byWidgetPredicate(
      (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
    );
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('group_filter_self_chip')),
      250,
      scrollable: groupScrollable.first,
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const ValueKey('group_filter_self_chip')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('group_filter_self_chip')));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Personal souvenir'),
      200,
      scrollable: groupScrollable.first,
    );
    expect(find.text('Personal souvenir'), findsOneWidget);
    expect(find.text('Boat cruise'), findsNothing);

    // Open Self Pay item detail -> verify Split Type = Self Pay & breakdown card
    await tester.tap(find.text('Personal souvenir'));
    await tester.pumpAndSettle();
    expect(find.text('Split Type'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('tx_detail_split_breakdown')),
      findsOneWidget,
    );
    expect(
      find.text('Paid 100% by payer · 0 owed by other members'),
      findsOneWidget,
    );
  });

  test('ReceiptParser extracts total, currency, merchant, and date from receipts and e-wallet screenshots', () {
    // 1. Malaysian printed receipt with Subtotal, SST, Grand Total, Cash & Change
    const myReceipt = '''
TAX INVOICE
ORIENTAL KOPI PAVILION
Date: 30/12/2026 12:45
Nasi Lemak        18.90
Polo Bun           6.50
Subtotal          25.40
SST 6%             1.52
GRAND TOTAL   RM  26.92
CASH TENDERED     50.00
CHANGE            23.08
''';
    final parsedMy = ReceiptParser.parse(
      myReceipt,
      allowedCurrencies: const ['MYR', 'SGD', 'USD'],
    );
    expect(parsedMy.amount, 26.92);
    expect(parsedMy.currency, 'MYR');
    expect(parsedMy.merchantTitle, 'ORIENTAL KOPI PAVILION');
    expect(parsedMy.date, DateTime(2026, 12, 30));
    expect(parsedMy.candidateAmounts.length, greaterThan(1));

    // 2. TNG eWallet screenshot (must ignore Wallet Balance RM 240.00)
    const tngScreenshot = '''
Payment Successful
FamilyMart Bukit Bintang
Amount Paid
-RM 18.50
Wallet Balance RM 240.00
31 Dec 2026
''';
    final parsedTng = ReceiptParser.parse(
      tngScreenshot,
      allowedCurrencies: const ['MYR', 'SGD'],
    );
    expect(parsedTng.amount, 18.50);
    expect(parsedTng.currency, 'MYR');
    expect(parsedTng.merchantTitle, 'FamilyMart Bukit Bintang');
    expect(parsedTng.date, DateTime(2026, 12, 31));

    // 3. Singapore receipt (S\$ -> SGD)
    const sgReceipt = '''
MARINA BAY CAFE
2026-12-25
Total Payable S\$ 45.80
''';
    final parsedSg = ReceiptParser.parse(
      sgReceipt,
      allowedCurrencies: const ['MYR', 'SGD', 'USD'],
    );
    expect(parsedSg.amount, 45.80);
    expect(parsedSg.currency, 'SGD');
    expect(parsedSg.merchantTitle, 'MARINA BAY CAFE');
    expect(parsedSg.date, DateTime(2026, 12, 25));
    expect(parsedSg.suggestedCategoryName, 'Food & Beverage');

    // 4. Chinese receipt (CNY + Chinese date + auto-suggest Food & Beverage & Credit Card)
    const zhReceipt = '''
电子小票
海底捞火锅（广州店）
2026年12月31日 19:20
实付金额 ¥ 168.50
信用卡支付
''';
    final parsedZh = ReceiptParser.parse(
      zhReceipt,
      allowedCurrencies: const ['MYR', 'CNY', 'JPY', 'SGD'],
    );
    expect(parsedZh.amount, 168.50);
    expect(parsedZh.currency, 'CNY');
    expect(parsedZh.merchantTitle, '海底捞火锅（广州店）');
    expect(parsedZh.date, DateTime(2026, 12, 31));
    expect(parsedZh.suggestedCategoryName, 'Food & Beverage');
    expect(parsedZh.suggestedPaymentMethodName, 'Credit Card');
    expect(parsedTng.suggestedPaymentMethodName, 'TNG');
  });

  testWidgets(
      '6-Month Trend, CSV Export, Split Settlement, Payer Filter, Profile Name & Change Password work',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final fakeApi = FakeFinanceApiClient();
    final stubCsv = _StubCsvShareService();

    await tester.pumpWidget(
      ProviderScope(
        overrides: authenticatedTestOverrides(
          api: fakeApi,
          extra: [csvShareServiceProvider.overrideWithValue(stubCsv)],
        ),
        child: const PersonalFinanceApp(),
      ),
    );
    await tester.pumpAndSettle();

    // 1. Home renders 6-Month Trend card
    final homeScrollable = find.byWidgetPredicate(
      (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
    );
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('home_six_month_trend_card')),
      250,
      scrollable: homeScrollable.first,
    );
    expect(
      find.byKey(const ValueKey('home_six_month_trend_card')),
      findsOneWidget,
    );

    // 2. Activity CSV export calls shareCsv with RFC-4180 CSV content
    await tester.tap(find.text('Activity'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('activity_export_csv_btn')));
    await tester.pumpAndSettle();
    expect(stubCsv.lastFileName, startsWith('daily_activity_'));
    expect(stubCsv.lastContent, contains('Chicken rice & iced tea'));

    // 3. Shared Group: Mark Split Paid inside Expense Details + Paid By filter + CSV export
    await tester.tap(find.text('Groups'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Singapore Trip 2026'));
    await tester.pumpAndSettle();

    final grpScroll = find.byWidgetPredicate(
      (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
    );
    await tester.scrollUntilVisible(
      find.text('Chilli crab dinner at Marina Bay'),
      250,
      scrollable: grpScroll.first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chilli crab dinner at Marina Bay'));
    await tester.pumpAndSettle();

    // Mark Mei Lin's split as Paid -> Settled badge appears
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('split_settle_btn_user-2')),
      200,
      scrollable: find
          .byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          )
          .first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('split_settle_btn_user-2')));
    await tester.pumpAndSettle();
    expect(find.text('Settled'), findsOneWidget);

    // Return to Group Detail -> Suggested Settlement cleared & Export CSV works
    await tester.scrollUntilVisible(
      find.byType(BackButton),
      -300,
      scrollable: find
          .byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          )
          .first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('group_suggested_settlements')),
      findsNothing,
    );
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('group_detail_more_menu')),
      -300,
      scrollable: find
          .byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          )
          .first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('group_detail_more_menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Export CSV'));
    await tester.pumpAndSettle();
    expect(stubCsv.lastFileName, contains('Singapore'));
    expect(stubCsv.lastContent, contains('Share Pay'));

    // 4. Profile: Edit Display Name & Change Password
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('profile_edit_name_btn')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('edit_display_name_field')),
      'Jayden Foo',
    );
    await tester.tap(find.byKey(const ValueKey('edit_display_name_save_btn')));
    await tester.pumpAndSettle();
    expect(find.text('Jayden Foo'), findsOneWidget);

    final profileScroll = find.byWidgetPredicate(
      (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
    );
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('settings_change_password_tile')),
      250,
      scrollable: profileScroll.first,
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('settings_change_password_tile')),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('change_pw_current_field')),
      'oldpass123',
    );
    await tester.enterText(
      find.byKey(const ValueKey('change_pw_new_field')),
      'newpass123',
    );
    await tester.enterText(
      find.byKey(const ValueKey('change_pw_confirm_field')),
      'newpass123',
    );
    await tester.ensureVisible(find.byKey(const ValueKey('change_pw_save_btn')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('change_pw_save_btn')));
    await tester.pumpAndSettle();
    expect(find.text('Password updated successfully'), findsOneWidget);
  });

  testWidgets(
      'Quick Add Scan Receipt auto-fills amount, currency, title, date and lets user switch candidate totals',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final stubScanner = _StubReceiptScannerService(
      ReceiptScanResult(
        amount: 26.92,
        candidateAmounts: const [26.92, 25.40],
        currency: 'MYR',
        merchantTitle: 'Oriental Kopi',
        date: DateTime.now(),
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: authenticatedTestOverrides(
          extra: [receiptScannerProvider.overrideWithValue(stubScanner)],
        ),
        child: const PersonalFinanceApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Add Expense'));
    await tester.pumpAndSettle();

    // Tap Scan Receipt -> Choose from Gallery
    await tester.tap(find.byKey(const ValueKey('quick_add_scan_receipt_btn')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('scan_receipt_gallery_option')));
    await tester.pumpAndSettle();

    expect(stubScanner.lastSource, ReceiptScanSource.gallery);
    expect(find.text('26.92'), findsOneWidget);
    expect(find.text('Oriental Kopi'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('scan_receipt_candidates_bar')),
      findsOneWidget,
    );

    // Tap runner-up candidate chip RM 25.40 -> updates Amount field cleanly
    await tester.tap(find.text('RM 25.40'));
    await tester.pumpAndSettle();
    expect(find.text('25.40'), findsOneWidget);

    await tester.ensureVisible(find.text('Save Expense'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Expense'));
    await tester.pumpAndSettle();

    // Verify saved expense appears in Daily Activity
    await tester.tap(find.text('Activity'));
    await tester.pumpAndSettle();
    expect(find.text('Oriental Kopi'), findsOneWidget);
    expect(find.text('-RM 25.40'), findsOneWidget);
  });
}

class _StubReceiptScannerService implements ReceiptScannerService {
  _StubReceiptScannerService(this.result);

  final ReceiptScanResult? result;
  ReceiptScanSource? lastSource;

  @override
  Future<ReceiptScanResult?> scanReceipt({
    required ReceiptScanSource source,
    List<String> allowedCurrencies = const [],
  }) async {
    lastSource = source;
    return result;
  }
}

class _StubCsvShareService implements CsvShareService {
  String? lastFileName;
  String? lastContent;
  String? lastSubject;

  @override
  Future<bool> shareCsv({
    required String fileName,
    required String content,
    required String subject,
  }) async {
    lastFileName = fileName;
    lastContent = content;
    lastSubject = subject;
    return true;
  }
}
