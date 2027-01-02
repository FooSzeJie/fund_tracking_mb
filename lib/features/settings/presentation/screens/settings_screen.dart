import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/config/app_env.dart';
import '../../../../core/config/app_version.dart';
import '../../../../core/l10n/l10n_extensions.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/state/finance_ui_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_alert.dart';
import '../../../../core/widgets/searchable_currency_picker.dart';
import '../../../../core/widgets/section_header.dart';

/// Profile & Finance Setup screen (Indigo Pocket Book).
/// Manages Default Monthly Revenue, Spending Categories, selection-only Payment Methods,
/// Home Currency, bilingual EN/ZH Language, Light/Dark/System Appearance, and Sign Out.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _showEditDefaultRevenueSheet(
    BuildContext context,
    FinanceUiState state,
  ) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      useRootNavigator: true,
      builder: (_) => _EditDefaultRevenueSheet(
        baseCurrency: state.baseCurrency,
        currentAmount: state.defaultMonthlyRevenue,
      ),
    );
  }

  Future<void> _handleUpdateTileTap(
    BuildContext context,
    WidgetRef ref,
    AppUpdateState currentState,
  ) async {
    if (currentState.isChecking || currentState.isDownloading) return;

    final notifier = ref.read(appUpdateProvider.notifier);

    // Already downloaded -> launch Android Package Installer directly.
    if (currentState.status == AppUpdateStatus.readyToInstall ||
        currentState.status == AppUpdateStatus.permissionRequired ||
        (currentState.status == AppUpdateStatus.error &&
            currentState.errorKind == AppUpdateErrorKind.installFailed)) {
      final result = await notifier.installDownloadedApk();
      if (!context.mounted) return;
      _notifyInstallOutcome(context, result);
      return;
    }

    // Download failed previously -> retry downloading the discovered APK directly.
    if (currentState.status == AppUpdateStatus.error &&
        currentState.errorKind == AppUpdateErrorKind.downloadFailed &&
        currentState.latestVersion != null) {
      final result = await notifier.downloadAndInstallUpdate();
      if (!context.mounted) return;
      _notifyInstallOutcome(context, result);
      return;
    }

    // Newer release already found -> reopen the release notes & install dialog.
    if (currentState.status == AppUpdateStatus.updateAvailable) {
      await _showUpdateAvailableDialog(context, ref, currentState);
      return;
    }

    // Check GitHub Releases for a newer version.
    final result = await notifier.checkForUpdates();
    if (!context.mounted) return;

    if (result.status == AppUpdateStatus.upToDate) {
      final l10n = context.l10n;
      AppAlert.success(
        context,
        l10n.settingsUpToDateSnack(result.currentVersion),
      );
    } else if (result.status == AppUpdateStatus.updateAvailable) {
      await _showUpdateAvailableDialog(context, ref, result);
    }
  }

  void _notifyInstallOutcome(BuildContext context, AppUpdateState result) {
    if (result.status == AppUpdateStatus.permissionRequired) {
      final l10n = context.l10n;
      AppAlert.show(
        context,
        l10n.settingsInstallPermissionSnack,
        tone: AppAlertTone.info,
        duration: const Duration(seconds: 5),
      );
    }
  }

  String _warningSummary(BuildContext context, FinanceUiState state) {
    final l10n = context.l10n;
    final val = state.spendingWarningValue;
    if (val == null || val <= 0) return l10n.spendingWarningOff;
    switch (state.spendingWarningMode) {
      case SpendingWarningMode.none:
        return l10n.spendingWarningOff;
      case SpendingWarningMode.percent:
        final pctStr = val.toStringAsFixed(val % 1 == 0 ? 0 : 1);
        return l10n.spendingWarningPercentSummary(pctStr);
      case SpendingWarningMode.amount:
        return l10n.spendingWarningAmountSummary(
          CurrencyFormatter.format(val, state.baseCurrency),
        );
    }
  }

  Future<void> _showSpendingWarningSheet(
    BuildContext context,
    FinanceUiState state,
  ) {
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _SpendingWarningSheet(
        baseCurrency: state.baseCurrency,
        currentMode: state.spendingWarningMode,
        currentValue: state.spendingWarningValue,
      ),
    );
  }

  Future<void> _showEditDisplayNameSheet(
    BuildContext context,
    FinanceUiState state,
  ) {
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _EditDisplayNameSheet(initialName: state.userName),
    );
  }

  Future<void> _showChangePasswordSheet(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const _ChangePasswordSheet(),
    );
  }

  Future<void> _showUpdateAvailableDialog(
    BuildContext context,
    WidgetRef ref,
    AppUpdateState updateState,
  ) async {
    final l10n = context.l10n;
    final palette = context.palette;
    final latest = updateState.latestVersion ?? updateState.currentVersion;
    final apkSize = AppUpdateNotifier.formatFileSize(updateState.apkSizeBytes);
    final hasApk = (updateState.apkDownloadUrl ?? '').isNotEmpty;

    final shouldDownload = await showDialog<bool>(
      context: context,
      useRootNavigator: true,
      builder: (dialogContext) {
        final dialogTheme = Theme.of(dialogContext);
        return AlertDialog(
          title: Text(l10n.settingsUpdateDialogTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.settingsUpdateDialogBody(
                  latest,
                  updateState.currentVersion,
                ),
              ),
              if (apkSize != null) ...[
                const SizedBox(height: 8),
                Text(
                  l10n.settingsUpdateApkSize(apkSize),
                  style: dialogTheme.textTheme.labelMedium?.copyWith(
                    color: palette.inkMuted,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
              if ((updateState.releaseNotes ?? '').trim().isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  constraints: const BoxConstraints(maxHeight: 200),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: palette.ledgerWell,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: palette.hairline),
                  ),
                  child: SingleChildScrollView(
                    child: Text(
                      updateState.releaseNotes!.trim(),
                      style: dialogTheme.textTheme.bodySmall,
                    ),
                  ),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.settingsUpdateLater),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(
                hasApk
                    ? l10n.settingsDownloadAndInstall
                    : l10n.settingsUpdateAction,
              ),
            ),
          ],
        );
      },
    );

    if (shouldDownload != true || !context.mounted) return;

    final result =
        await ref.read(appUpdateProvider.notifier).downloadAndInstallUpdate();
    if (!context.mounted) return;
    _notifyInstallOutcome(context, result);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(financeUiProvider);
    final env = ref.watch(appEnvProvider);
    final updateState = ref.watch(appUpdateProvider);
    final notifier = ref.read(financeUiProvider.notifier);
    final theme = Theme.of(context);
    final palette = context.palette;
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navProfile)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 104),
            children: [
              // Indigo Pocket Book Identity Crest Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: palette.headerSurface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: palette.headerBorder),
                ),
                child: Row(
                  children: [
                    ExcludeSemantics(
                      child: Container(
                        width: 48,
                        height: 48,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: palette.headerWell,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: palette.headerWellBorder),
                        ),
                        child: Text(
                          state.userName.isNotEmpty
                              ? state.userName[0].toUpperCase()
                              : 'U',
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: palette.headerOnSurface,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            state.userName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: palette.headerOnSurface,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            state.userEmail,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: palette.headerOnSurfaceMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      key: const ValueKey('profile_edit_name_btn'),
                      tooltip: l10n.profileEditNameTooltip,
                      onPressed: () =>
                          _showEditDisplayNameSheet(context, state),
                      icon: Icon(
                        Icons.edit_outlined,
                        size: 19,
                        color: palette.headerOnSurface,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: palette.headerWell,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: palette.headerWellBorder),
                      ),
                      child: Text(
                        state.baseCurrency,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: palette.headerOnSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              // Finance Setup Section
              SectionHeader(title: l10n.profileManagementSection),
              const SizedBox(height: 10),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      onTap: () =>
                          _showEditDefaultRevenueSheet(context, state),
                      leading: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: palette.savingsSoft,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.savings_outlined,
                          size: 19,
                          color: palette.savings,
                        ),
                      ),
                      title: Text(
                        l10n.profileDefaultRevenue,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        CurrencyFormatter.format(
                          state.defaultMonthlyRevenue,
                          state.baseCurrency,
                        ),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: palette.savings,
                          fontWeight: FontWeight.w700,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                    ),
                    const Divider(indent: 66),
                    ListTile(
                      key: const ValueKey('settings_spending_warning_tile'),
                      onTap: () =>
                          _showSpendingWarningSheet(context, state),
                      leading: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: palette.expense.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.warning_amber_rounded,
                          size: 19,
                          color: palette.expense,
                        ),
                      ),
                      title: Text(
                        l10n.profileSpendingWarning,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        _warningSummary(context, state),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                    ),
                    const Divider(indent: 66),
                    ListTile(
                      key: const ValueKey('settings_fixed_expenses_tile'),
                      onTap: () => context.push('/fixed-expenses'),
                      leading: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: palette.fx.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.event_repeat_rounded,
                          size: 19,
                          color: palette.fx,
                        ),
                      ),
                      title: Text(
                        l10n.fixedExpensesTitle,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        l10n.profileFixedExpensesSubtitle(
                          state.fixedExpenses.where((f) => f.active).length,
                        ),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                    ),
                    const Divider(indent: 66),
                    ListTile(
                      onTap: () => context.push('/categories'),
                      leading: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.category_outlined,
                          size: 19,
                          color: theme.colorScheme.onPrimaryContainer,
                        ),
                      ),
                      title: Text(
                        l10n.categoriesTitle,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        l10n.profileCategoriesSubtitle(state.categories.length),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                    ),
                    const Divider(indent: 66),
                    ListTile(
                      onTap: () => context.push('/payment-methods'),
                      leading: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: palette.travelSoft,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.credit_card_outlined,
                          size: 19,
                          color: palette.travel,
                        ),
                      ),
                      title: Text(
                        l10n.paymentMethodsTitle,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        l10n.profilePaymentMethodsSubtitle(
                          state.paymentMethods.length,
                        ),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              // App Preferences Section
              SectionHeader(title: l10n.settingsPreferences),
              const SizedBox(height: 10),
              Card(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.currency_exchange_rounded,
                            size: 20,
                            color: palette.fx,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              l10n.settingsBaseCurrency,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Semantics(
                            button: true,
                            label:
                                '${l10n.settingsBaseCurrency}: ${state.baseCurrency}',
                            child: InkWell(
                              key: const ValueKey(
                                'settings_base_currency_picker',
                              ),
                              borderRadius: BorderRadius.circular(10),
                              onTap: () async {
                                final selected =
                                    await showSearchableCurrencyPicker(
                                  context,
                                  currencies: state.availableCurrencies,
                                  selectedCurrency: state.baseCurrency,
                                  title: l10n.settingsBaseCurrency,
                                );
                                if (selected == null ||
                                    selected == state.baseCurrency ||
                                    !context.mounted) {
                                  return;
                                }
                                try {
                                  await notifier.setBaseCurrency(selected);
                                } on ApiException catch (e) {
                                  if (!context.mounted) return;
                                  AppAlert.error(context, e.message);
                                }
                              },
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 8,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      state.baseCurrency,
                                      style:
                                          theme.textTheme.bodyMedium?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Icon(
                                      Icons.keyboard_arrow_down_rounded,
                                      size: 20,
                                      color: palette.inkMuted,
                                    ),
                                  ],
                                ),
                              ),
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
                          Row(
                            children: [
                              const Icon(Icons.translate_rounded, size: 19),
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
                          Row(
                            children: [
                              const Icon(Icons.contrast_rounded, size: 19),
                              const SizedBox(width: 10),
                              Text(
                                l10n.settingsAppearance,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            child: SegmentedButton<ThemeMode>(
                              showSelectedIcon: false,
                              segments: [
                                ButtonSegment(
                                  value: ThemeMode.system,
                                  label: Text(
                                    l10n.themeSystem,
                                    maxLines: 1,
                                    softWrap: false,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                ButtonSegment(
                                  value: ThemeMode.light,
                                  label: Text(
                                    l10n.themeLight,
                                    maxLines: 1,
                                    softWrap: false,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                ButtonSegment(
                                  value: ThemeMode.dark,
                                  label: Text(
                                    l10n.themeDark,
                                    maxLines: 1,
                                    softWrap: false,
                                    overflow: TextOverflow.ellipsis,
                                  ),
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
              const SizedBox(height: 22),

              // Account & Security Section
              SectionHeader(title: l10n.profileSecuritySection),
              const SizedBox(height: 10),
              Card(
                child: ListTile(
                  key: const ValueKey('settings_change_password_tile'),
                  onTap: () => _showChangePasswordSheet(context),
                  leading: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.lock_outline_rounded,
                      size: 19,
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                  title: Text(
                    l10n.profileChangePassword,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(l10n.profileChangePasswordSubtitle),
                  trailing: const Icon(Icons.chevron_right_rounded),
                ),
              ),
              const SizedBox(height: 22),

              // App & Version Update Check Section
              SectionHeader(
                title: l10n.settingsAppSection,
                trailingHint: env.isDev ? env.label : null,
              ),
              const SizedBox(height: 10),
              Card(
                child: _AppUpdateTile(
                  updateState: updateState,
                  onTap: (updateState.isChecking || updateState.isDownloading)
                      ? null
                      : () => _handleUpdateTileTap(context, ref, updateState),
                  onCancelDownload: () =>
                      ref.read(appUpdateProvider.notifier).cancelDownload(),
                ),
              ),
              const SizedBox(height: 20),

              FilledButton.icon(
                onPressed: () async {
                  await notifier.signOut();
                  if (!context.mounted) return;
                  context.go('/login');
                },
                style: FilledButton.styleFrom(
                  backgroundColor: palette.actionDestructive,
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.logout_rounded, size: 19),
                label: Text(l10n.btnSignOut),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AppUpdateTile extends StatelessWidget {
  const _AppUpdateTile({
    required this.updateState,
    required this.onTap,
    required this.onCancelDownload,
  });

  final AppUpdateState updateState;
  final VoidCallback? onTap;
  final VoidCallback onCancelDownload;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.palette;
    final l10n = context.l10n;
    final targetVersion =
        updateState.latestVersion ?? updateState.currentVersion;

    final errorSubtitle = switch (updateState.errorKind) {
      AppUpdateErrorKind.downloadFailed => l10n.settingsDownloadFailedSubtitle,
      AppUpdateErrorKind.installFailed => l10n.settingsInstallFailedSubtitle,
      AppUpdateErrorKind.checkFailed ||
      null =>
        l10n.settingsUpdateFailedSubtitle,
    };

    final (
      Color iconBg,
      Color iconColor,
      IconData iconData,
      String subtitleText,
      Color? subtitleColor,
      Widget trailingWidget,
    ) = switch (updateState.status) {
      AppUpdateStatus.checking => (
          theme.colorScheme.primaryContainer,
          theme.colorScheme.onPrimaryContainer,
          Icons.system_update_outlined,
          l10n.settingsCheckingUpdates,
          null,
          const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2.2),
          ),
        ),
      AppUpdateStatus.downloading => (
          theme.colorScheme.primaryContainer,
          theme.colorScheme.onPrimaryContainer,
          Icons.downloading_rounded,
          updateState.downloadProgress == null
              ? l10n.settingsDownloadingIndeterminate(targetVersion)
              : l10n.settingsDownloadingUpdate(
                  targetVersion,
                  updateState.downloadPercent,
                ),
          theme.colorScheme.primary,
          TextButton(
            onPressed: onCancelDownload,
            style: TextButton.styleFrom(
              visualDensity: VisualDensity.compact,
              padding: const EdgeInsets.symmetric(horizontal: 10),
            ),
            child: Text(l10n.commonCancel),
          ),
        ),
      AppUpdateStatus.readyToInstall => (
          palette.savingsSoft,
          palette.savings,
          Icons.install_mobile_rounded,
          l10n.settingsReadyToInstallSubtitle(targetVersion),
          palette.savings,
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
            decoration: BoxDecoration(
              color: palette.actionPrimary,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              l10n.settingsInstallAction,
              style: theme.textTheme.labelMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      AppUpdateStatus.permissionRequired => (
          palette.travelSoft,
          palette.travel,
          Icons.admin_panel_settings_outlined,
          l10n.settingsInstallPermissionSubtitle,
          palette.travel,
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
            decoration: BoxDecoration(
              color: palette.actionPrimary,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              l10n.settingsInstallAction,
              style: theme.textTheme.labelMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      AppUpdateStatus.upToDate => (
          palette.savingsSoft,
          palette.savings,
          Icons.verified_outlined,
          l10n.settingsUpToDate(updateState.currentVersion),
          palette.savings,
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: palette.savingsSoft,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.check_rounded,
                  size: 14,
                  color: palette.savings,
                ),
                const SizedBox(width: 4),
                Text(
                  l10n.settingsLatestBadge,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: palette.savings,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      AppUpdateStatus.updateAvailable => (
          theme.colorScheme.primaryContainer,
          theme.colorScheme.onPrimaryContainer,
          Icons.system_update_outlined,
          l10n.settingsUpdateAvailableSubtitle(targetVersion),
          theme.colorScheme.primary,
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
            decoration: BoxDecoration(
              color: palette.actionPrimary,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              l10n.settingsUpdateAction,
              style: theme.textTheme.labelMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      AppUpdateStatus.error => (
          palette.expenseSoft,
          palette.expense,
          Icons.error_outline_rounded,
          errorSubtitle,
          palette.expense,
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: palette.expenseSoft,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              l10n.settingsRetryAction,
              style: theme.textTheme.labelMedium?.copyWith(
                color: palette.expense,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      AppUpdateStatus.idle => (
          theme.colorScheme.primaryContainer,
          theme.colorScheme.onPrimaryContainer,
          Icons.system_update_outlined,
          l10n.settingsCurrentVersion(
            updateState.currentVersion,
            updateState.buildNumber,
          ),
          null,
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              l10n.settingsCheckAction,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onPrimaryContainer,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
    };

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ListTile(
          key: const ValueKey('check_for_updates_tile'),
          onTap: onTap,
          leading: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              iconData,
              size: 19,
              color: iconColor,
            ),
          ),
          title: Text(
            l10n.settingsCheckUpdates,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            subtitleText,
            style: subtitleColor == null
                ? const TextStyle(
                    fontFeatures: [FontFeature.tabularFigures()],
                  )
                : theme.textTheme.bodySmall?.copyWith(
                    color: subtitleColor,
                    fontWeight: FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
          ),
          trailing: trailingWidget,
        ),
        if (updateState.isDownloading)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                key: const ValueKey('update_download_progress'),
                value: updateState.downloadProgress,
                minHeight: 5,
                backgroundColor: palette.ledgerWell,
                color: palette.actionPrimary,
              ),
            ),
          ),
      ],
    );
  }
}

class _EditDefaultRevenueSheet extends ConsumerStatefulWidget {
  const _EditDefaultRevenueSheet({
    required this.baseCurrency,
    required this.currentAmount,
  });

  final String baseCurrency;
  final double currentAmount;

  @override
  ConsumerState<_EditDefaultRevenueSheet> createState() =>
      _EditDefaultRevenueSheetState();
}

class _EditDefaultRevenueSheetState
    extends ConsumerState<_EditDefaultRevenueSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.currentAmount.toStringAsFixed(2),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting || !_formKey.currentState!.validate()) return;
    final l10n = context.l10n;

    setState(() => _submitting = true);
    try {
      await ref.read(financeUiProvider.notifier).setDefaultMonthlyRevenue(
            double.parse(_controller.text.trim()),
          );
      if (!mounted) return;
      AppAlert.success(context, l10n.profileDefaultRevenueSaved);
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
                      l10n.profileEditDefaultRevenueTitle,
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
                l10n.profileDefaultRevenueSubtitle,
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _controller,
                autofocus: true,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
                decoration: InputDecoration(
                  labelText: l10n.revenueAmountLabel(widget.baseCurrency),
                ),
                validator: (v) {
                  final parsed = double.tryParse((v ?? '').trim());
                  if (parsed == null || parsed < 0) {
                    return l10n.validationNonNegativeAmount;
                  }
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
                    : Text(l10n.commonSave),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SpendingWarningSheet extends ConsumerStatefulWidget {
  const _SpendingWarningSheet({
    required this.baseCurrency,
    required this.currentMode,
    required this.currentValue,
  });

  final String baseCurrency;
  final SpendingWarningMode currentMode;
  final double? currentValue;

  @override
  ConsumerState<_SpendingWarningSheet> createState() =>
      _SpendingWarningSheetState();
}

class _SpendingWarningSheetState extends ConsumerState<_SpendingWarningSheet> {
  final _formKey = GlobalKey<FormState>();
  final _valueController = TextEditingController();
  late SpendingWarningMode _mode;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _mode = widget.currentMode;
    if (widget.currentValue != null && widget.currentValue! > 0) {
      _valueController.text = _mode == SpendingWarningMode.percent
          ? widget.currentValue!
              .toStringAsFixed(widget.currentValue! % 1 == 0 ? 0 : 1)
          : widget.currentValue!.toStringAsFixed(2);
    } else if (_mode == SpendingWarningMode.percent) {
      _valueController.text = '80';
    }
  }

  @override
  void dispose() {
    _valueController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) return;
    if (_mode != SpendingWarningMode.none &&
        !_formKey.currentState!.validate()) {
      return;
    }

    final l10n = context.l10n;
    final parsed = _mode == SpendingWarningMode.none
        ? null
        : double.parse(_valueController.text.trim());

    setState(() => _submitting = true);
    try {
      await ref.read(financeUiProvider.notifier).setSpendingWarning(
            mode: _mode,
            value: parsed,
          );
      if (!mounted) return;
      AppAlert.success(context, l10n.spendingWarningSavedSnack);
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
                      l10n.spendingWarningSheetTitle,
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
                l10n.spendingWarningSheetSubtitle,
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 14),
              SegmentedButton<SpendingWarningMode>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: SpendingWarningMode.none,
                    label: Text(
                      l10n.spendingWarningModeOff,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  ButtonSegment(
                    value: SpendingWarningMode.percent,
                    label: Text(
                      l10n.spendingWarningModePercent,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  ButtonSegment(
                    value: SpendingWarningMode.amount,
                    label: Text(
                      l10n.spendingWarningModeAmount,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
                selected: {_mode},
                onSelectionChanged: (sel) {
                  setState(() {
                    _mode = sel.first;
                    if (_mode == SpendingWarningMode.percent &&
                        _valueController.text.trim().isEmpty) {
                      _valueController.text = '80';
                    }
                  });
                },
              ),
              if (_mode != SpendingWarningMode.none) ...[
                const SizedBox(height: 14),
                TextFormField(
                  key: const ValueKey('spending_warning_value_field'),
                  controller: _valueController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                  decoration: InputDecoration(
                    labelText: _mode == SpendingWarningMode.percent
                        ? l10n.spendingWarningPercentLabel
                        : l10n.spendingWarningAmountLabel(widget.baseCurrency),
                  ),
                  validator: (v) {
                    final parsed = double.tryParse((v ?? '').trim());
                    if (_mode == SpendingWarningMode.percent) {
                      if (parsed == null || parsed <= 0 || parsed > 100) {
                        return l10n.validationPercentRange;
                      }
                      return null;
                    }
                    if (parsed == null || parsed <= 0) {
                      return l10n.validationAmountPositive;
                    }
                    return null;
                  },
                ),
              ],
              const SizedBox(height: 18),
              FilledButton(
                key: const ValueKey('spending_warning_save_btn'),
                onPressed: _submitting ? null : _submit,
                child: _submitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.commonSave),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EditDisplayNameSheet extends ConsumerStatefulWidget {
  const _EditDisplayNameSheet({required this.initialName});

  final String initialName;

  @override
  ConsumerState<_EditDisplayNameSheet> createState() =>
      _EditDisplayNameSheetState();
}

class _EditDisplayNameSheetState extends ConsumerState<_EditDisplayNameSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting || !_formKey.currentState!.validate()) return;
    final l10n = context.l10n;
    setState(() => _submitting = true);
    try {
      await ref
          .read(financeUiProvider.notifier)
          .updateDisplayName(_nameController.text.trim());
      if (!mounted) return;
      AppAlert.success(context, l10n.profileDisplayNameUpdatedSnack);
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
                      l10n.profileEditNameTitle,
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
              const SizedBox(height: 12),
              TextFormField(
                key: const ValueKey('edit_display_name_field'),
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: l10n.fieldFullName,
                  prefixIcon: const Icon(Icons.person_outline_rounded),
                ),
                validator: (v) =>
                    (v ?? '').trim().isEmpty ? l10n.validationEnterYourName : null,
              ),
              const SizedBox(height: 18),
              FilledButton(
                key: const ValueKey('edit_display_name_save_btn'),
                onPressed: _submitting ? null : _submit,
                child: _submitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.commonSave),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChangePasswordSheet extends ConsumerStatefulWidget {
  const _ChangePasswordSheet();

  @override
  ConsumerState<_ChangePasswordSheet> createState() =>
      _ChangePasswordSheetState();
}

class _ChangePasswordSheetState extends ConsumerState<_ChangePasswordSheet> {
  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscure = true;
  bool _submitting = false;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting || !_formKey.currentState!.validate()) return;
    final l10n = context.l10n;
    setState(() => _submitting = true);
    try {
      await ref.read(financeUiProvider.notifier).changePassword(
            currentPassword: _currentController.text,
            newPassword: _newController.text,
          );
      if (!mounted) return;
      AppAlert.success(context, l10n.changePasswordSuccessSnack);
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
                      l10n.changePasswordTitle,
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    onPressed: () => setState(() => _obscure = !_obscure),
                    icon: Icon(
                      _obscure
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                    tooltip: _obscure
                        ? l10n.showPasswordTooltip
                        : l10n.hidePasswordTooltip,
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                    tooltip: l10n.commonClose,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const ValueKey('change_pw_current_field'),
                controller: _currentController,
                obscureText: _obscure,
                decoration: InputDecoration(
                  labelText: l10n.changePasswordCurrentLabel,
                  prefixIcon: const Icon(Icons.lock_outline_rounded),
                ),
                validator: (v) =>
                    (v ?? '').isEmpty ? l10n.changePasswordCurrentLabel : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const ValueKey('change_pw_new_field'),
                controller: _newController,
                obscureText: _obscure,
                decoration: InputDecoration(
                  labelText: l10n.changePasswordNewLabel,
                  prefixIcon: const Icon(Icons.key_outlined),
                ),
                validator: (v) {
                  if ((v ?? '').length < 8) {
                    return l10n.changePasswordMinLengthError;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const ValueKey('change_pw_confirm_field'),
                controller: _confirmController,
                obscureText: _obscure,
                decoration: InputDecoration(
                  labelText: l10n.changePasswordConfirmLabel,
                  prefixIcon: const Icon(Icons.check_circle_outline_rounded),
                ),
                validator: (v) {
                  if (v != _newController.text) {
                    return l10n.changePasswordMismatchError;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 18),
              FilledButton(
                key: const ValueKey('change_pw_save_btn'),
                onPressed: _submitting ? null : _submit,
                child: _submitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.commonSave),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
