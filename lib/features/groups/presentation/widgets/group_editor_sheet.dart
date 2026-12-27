import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/l10n_extensions.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/state/finance_ui_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';

/// Opens the Travel / Event Group Create or Edit bottom sheet on the root navigator
/// so it renders cleanly above the bottom navigation bar and floating action button.
Future<void> showGroupEditorSheet(
  BuildContext context, {
  TravelGroup? existing,
  VoidCallback? onDeleted,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => GroupEditorSheet(
      existing: existing,
      onDeleted: onDeleted,
    ),
  );
}

/// Prompts the user to confirm deleting a travel/event group (and its scoped
/// group expenses only), then removes it and displays a snackbar confirmation.
/// Returns `true` if the group was deleted.
Future<bool> confirmAndDeleteGroup(
  BuildContext context,
  WidgetRef ref,
  TravelGroup group,
) async {
  final l10n = context.l10n;
  final palette = context.palette;
  final expenseCount =
      ref.read(financeUiProvider).expensesForGroup(group.id).length;

  final confirmed = await showDialog<bool>(
    context: context,
    useRootNavigator: true,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.deleteGroupConfirmTitle(group.name)),
      content: Text(l10n.deleteGroupConfirmBody(expenseCount)),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          style: FilledButton.styleFrom(
            backgroundColor: palette.actionDestructive,
            foregroundColor: Colors.white,
          ),
          child: Text(l10n.commonDelete),
        ),
      ],
    ),
  );

  if (confirmed != true || !context.mounted) return false;

  final messenger = ScaffoldMessenger.of(context);
  try {
    await ref.read(financeUiProvider.notifier).deleteGroup(group.id);
    if (context.mounted) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.groupsDeletedSnack)));
    }
    return true;
  } on ApiException catch (e) {
    if (context.mounted) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
    return false;
  }
}

class GroupEditorSheet extends ConsumerStatefulWidget {
  const GroupEditorSheet({
    super.key,
    this.existing,
    this.onDeleted,
  });

  final TravelGroup? existing;
  final VoidCallback? onDeleted;

  @override
  ConsumerState<GroupEditorSheet> createState() => _GroupEditorSheetState();
}

class _GroupEditorSheetState extends ConsumerState<GroupEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  final _budgetController = TextEditingController();

  late GroupMode _mode;
  late String _currency;
  bool _submitting = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    if (existing != null) {
      _nameController.text = existing.name;
      _descController.text = existing.description;
      _budgetController.text = existing.currency == 'JPY'
          ? existing.budgetAmount.toStringAsFixed(0)
          : existing.budgetAmount.toStringAsFixed(2);
      _mode = existing.mode;
      _currency = existing.currency;
    } else {
      _mode = GroupMode.personal;
      _currency = ref.read(financeUiProvider).baseCurrency;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _budgetController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting || !_formKey.currentState!.validate()) return;
    final notifier = ref.read(financeUiProvider.notifier);
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final budget = double.parse(_budgetController.text.trim());

    setState(() => _submitting = true);
    try {
      if (_isEditing) {
        await notifier.updateGroup(
          id: widget.existing!.id,
          name: _nameController.text,
          description: _descController.text,
          mode: _mode,
          currency: _currency,
          budgetAmount: budget,
        );
        if (!mounted) return;
        Navigator.of(context).pop();
        messenger
            .showSnackBar(SnackBar(content: Text(l10n.groupsUpdatedSnack)));
      } else {
        await notifier.addGroup(
          name: _nameController.text,
          description: _descController.text,
          mode: _mode,
          currency: _currency,
          budgetAmount: budget,
        );
        if (!mounted) return;
        Navigator.of(context).pop();
        messenger
            .showSnackBar(SnackBar(content: Text(l10n.groupsCreatedSnack)));
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _handleDelete() async {
    final existing = widget.existing;
    if (existing == null) return;
    final deleted = await confirmAndDeleteGroup(context, ref, existing);
    if (deleted && mounted) {
      Navigator.of(context).pop();
      widget.onDeleted?.call();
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
                      _isEditing
                          ? l10n.groupsEditSheetTitle
                          : l10n.groupsCreateSheetTitle,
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
              SegmentedButton<GroupMode>(
                segments: [
                  ButtonSegment(
                    value: GroupMode.personal,
                    label: Text(l10n.commonPersonal),
                    icon: const Icon(Icons.person_outline, size: 17),
                  ),
                  ButtonSegment(
                    value: GroupMode.shared,
                    label: Text(l10n.commonShared),
                    icon: const Icon(Icons.groups_outlined, size: 17),
                  ),
                ],
                selected: {_mode},
                onSelectionChanged: (selection) =>
                    setState(() => _mode = selection.first),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: l10n.fieldGroupName,
                  hintText: l10n.fieldGroupNameHint,
                ),
                validator: (v) =>
                    (v ?? '').trim().isEmpty ? l10n.validationGroupName : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descController,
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
                      controller: _budgetController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: l10n.fieldStartingBudget,
                        hintText: '5000',
                      ),
                      validator: (v) {
                        final parsed = double.tryParse((v ?? '').trim());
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
                      initialValue: _currency,
                      decoration: InputDecoration(
                        labelText: l10n.commonCurrency,
                      ),
                      items: CurrencyFormatter.mergeCurrencies(
                        ref.watch(financeUiProvider).availableCurrencies,
                        ensureIncluded: [_currency],
                      )
                          .map(
                            (c) => DropdownMenuItem(
                              value: c,
                              child: Text(
                                c,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _currency = v);
                      },
                    ),
                  ),
                ],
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
                    : Text(
                        _isEditing ? l10n.btnUpdateGroup : l10n.btnCreateGroup,
                      ),
              ),
              if (_isEditing) ...[
                const SizedBox(height: 10),
                FilledButton.icon(
                  onPressed: _submitting ? null : _handleDelete,
                  style: FilledButton.styleFrom(
                    backgroundColor: palette.actionDestructive,
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.delete_outline_rounded, size: 19),
                  label: Text(l10n.commonDelete),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
