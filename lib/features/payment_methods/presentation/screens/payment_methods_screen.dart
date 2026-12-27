import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/l10n_extensions.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/state/finance_ui_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/section_header.dart';

/// Payment Methods management screen (selection-only tags; no wallet balances or transfers).
class PaymentMethodsScreen extends ConsumerWidget {
  const PaymentMethodsScreen({super.key});

  static const List<IconData> _iconOptions = [
    Icons.qr_code_scanner_rounded,
    Icons.credit_card_outlined,
    Icons.payments_outlined,
    Icons.smartphone_outlined,
    Icons.account_balance_outlined,
    Icons.contactless_outlined,
    Icons.shopping_cart_outlined,
    Icons.more_horiz_rounded,
  ];

  Future<void> _showMethodEditor(
    BuildContext context,
    WidgetRef ref, {
    PaymentMethodItem? existing,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _PaymentMethodEditorSheet(existing: existing),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(financeUiProvider);
    final theme = Theme.of(context);
    final palette = context.palette;
    final l10n = context.l10n;

    final systemMethods =
        state.paymentMethods.where((m) => m.isSystem).toList();
    final customMethods =
        state.paymentMethods.where((m) => !m.isSystem).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.paymentMethodsTitle),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton.tonalIcon(
              onPressed: () => _showMethodEditor(context, ref),
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 38),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                backgroundColor: theme.colorScheme.primaryContainer,
                foregroundColor: theme.colorScheme.onPrimaryContainer,
              ),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(l10n.paymentMethodsNewButton),
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: RefreshIndicator(
            onRefresh: () =>
                ref.read(financeUiProvider.notifier).refreshAllData(),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
            children: [
              // Explicit selection-only tag banner
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: palette.ledgerWell,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: palette.hairline),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      size: 16,
                      color: palette.inkMuted,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.paymentMethodsSubtitle,
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              SectionHeader(title: l10n.paymentMethodsCustomSection),
              const SizedBox(height: 10),
              if (customMethods.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Text(
                      l10n.paymentMethodsCustomEmpty,
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                )
              else
                Card(
                  child: Column(
                    children: [
                      for (var i = 0; i < customMethods.length; i++) ...[
                        ListTile(
                          leading: Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primaryContainer,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              customMethods[i].icon,
                              size: 19,
                              color: theme.colorScheme.onPrimaryContainer,
                            ),
                          ),
                          title: Text(
                            customMethods[i].name,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                onPressed: () => _showMethodEditor(
                                  context,
                                  ref,
                                  existing: customMethods[i],
                                ),
                                icon: const Icon(Icons.edit_outlined, size: 19),
                                tooltip: l10n.commonEdit,
                              ),
                              IconButton(
                                onPressed: () async {
                                  final messenger =
                                      ScaffoldMessenger.of(context);
                                  try {
                                    await ref
                                        .read(financeUiProvider.notifier)
                                        .deletePaymentMethod(
                                          customMethods[i].id,
                                        );
                                    if (!context.mounted) return;
                                    messenger.showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          l10n.paymentMethodsDeletedSnack,
                                        ),
                                      ),
                                    );
                                  } on ApiException catch (e) {
                                    if (!context.mounted) return;
                                    messenger.showSnackBar(
                                      SnackBar(content: Text(e.message)),
                                    );
                                  }
                                },
                                icon: Icon(
                                  Icons.delete_outline_rounded,
                                  size: 19,
                                  color: palette.expense,
                                ),
                                tooltip: l10n.commonDelete,
                              ),
                            ],
                          ),
                        ),
                        if (i < customMethods.length - 1)
                          const Divider(indent: 66),
                      ],
                    ],
                  ),
                ),
              const SizedBox(height: 22),

              SectionHeader(title: l10n.paymentMethodsSystemSection),
              const SizedBox(height: 10),
              Card(
                child: Column(
                  children: [
                    for (var i = 0; i < systemMethods.length; i++) ...[
                      ListTile(
                        leading: Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: palette.ledgerWell,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            systemMethods[i].icon,
                            size: 19,
                            color: palette.inkPrimary,
                          ),
                        ),
                        title: Text(
                          localizedPaymentMethodName(systemMethods[i], l10n),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        trailing: Text(
                          l10n.commonSystemDefault,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: palette.inkMuted,
                          ),
                        ),
                      ),
                      if (i < systemMethods.length - 1)
                        const Divider(indent: 66),
                    ],
                  ],
                ),
              ),
            ],
          ),
          ),
        ),
      ),
    );
  }
}

class _PaymentMethodEditorSheet extends ConsumerStatefulWidget {
  const _PaymentMethodEditorSheet({this.existing});

  final PaymentMethodItem? existing;

  @override
  ConsumerState<_PaymentMethodEditorSheet> createState() =>
      _PaymentMethodEditorSheetState();
}

class _PaymentMethodEditorSheetState
    extends ConsumerState<_PaymentMethodEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late IconData _selectedIcon;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.existing?.name ?? '');
    _selectedIcon =
        widget.existing?.icon ?? PaymentMethodsScreen._iconOptions.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting || !_formKey.currentState!.validate()) return;
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final notifier = ref.read(financeUiProvider.notifier);

    setState(() => _submitting = true);
    try {
      if (widget.existing == null) {
        await notifier.addPaymentMethod(
          name: _nameController.text,
          icon: _selectedIcon,
        );
      } else {
        await notifier.updatePaymentMethod(
          id: widget.existing!.id,
          name: _nameController.text,
          icon: _selectedIcon,
        );
      }
      if (!mounted) return;
      Navigator.of(context).pop();
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.paymentMethodsSavedSnack)),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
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
                      widget.existing == null
                          ? l10n.paymentMethodsCreateTitle
                          : l10n.paymentMethodsEditTitle,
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
              const SizedBox(height: 14),
              TextFormField(
                controller: _nameController,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: l10n.paymentMethodsNameLabel,
                  hintText: l10n.paymentMethodsNameHint,
                ),
                validator: (v) => (v ?? '').trim().isEmpty
                    ? l10n.paymentMethodsNameRequired
                    : null,
              ),
              const SizedBox(height: 16),
              Text(
                l10n.categoriesIconLabel,
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var idx = 0;
                      idx < PaymentMethodsScreen._iconOptions.length;
                      idx++)
                    Builder(
                      builder: (context) {
                        final icon = PaymentMethodsScreen._iconOptions[idx];
                        final active = icon == _selectedIcon;
                        return Semantics(
                          button: true,
                          selected: active,
                          label: '${l10n.categoriesIconLabel} ${idx + 1}',
                          child: Material(
                            color: active
                                ? theme.colorScheme.primaryContainer
                                : palette.ledgerWell,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                              side: BorderSide(
                                color: active
                                    ? theme.colorScheme.primary
                                    : palette.hairline,
                                width: active ? 1.6 : 1,
                              ),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: () =>
                                  setState(() => _selectedIcon = icon),
                              child: SizedBox(
                                width: 48,
                                height: 48,
                                child: Icon(
                                  icon,
                                  size: 20,
                                  color: active
                                      ? theme.colorScheme.onPrimaryContainer
                                      : palette.inkMuted,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
              const SizedBox(height: 20),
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
