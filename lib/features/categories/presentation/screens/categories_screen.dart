import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/l10n_extensions.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/state/finance_ui_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/section_header.dart';

/// Spending Categories management screen: read-only System Defaults + full
/// user-created Custom Categories CRUD (name, icon, and color swatch).
class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  static const List<IconData> _iconOptions = [
    Icons.local_cafe_outlined,
    Icons.pets_outlined,
    Icons.fitness_center_outlined,
    Icons.medical_services_outlined,
    Icons.school_outlined,
    Icons.card_giftcard_outlined,
    Icons.movie_outlined,
    Icons.home_outlined,
    Icons.checkroom_outlined,
    Icons.flight_outlined,
    Icons.music_note_outlined,
    Icons.build_outlined,
  ];

  static const List<Color> _colorOptions = [
    Color(0xFFC84B31),
    Color(0xFF0F766E),
    Color(0xFF1E5B94),
    Color(0xFFB86B1B),
    Color(0xFF7C3AED),
    Color(0xFFDB2777),
    Color(0xFF0891B2),
    Color(0xFF4D7C0F),
  ];

  Future<void> _showCategoryEditor(
    BuildContext context,
    WidgetRef ref, {
    CategoryItem? existing,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _CategoryEditorSheet(existing: existing),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(financeUiProvider);
    final theme = Theme.of(context);
    final palette = context.palette;
    final l10n = context.l10n;

    final systemCats = state.categories.where((c) => c.isSystem).toList();
    final customCats = state.categories.where((c) => !c.isSystem).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.categoriesTitle),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton.tonalIcon(
              onPressed: () => _showCategoryEditor(context, ref),
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 38),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                backgroundColor: theme.colorScheme.primaryContainer,
                foregroundColor: theme.colorScheme.onPrimaryContainer,
              ),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(l10n.categoriesNewButton),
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
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
            children: [
              SectionHeader(title: l10n.categoriesCustomSection),
              const SizedBox(height: 10),
              if (customCats.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Text(
                      l10n.categoriesCustomEmpty,
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                )
              else
                Card(
                  child: Column(
                    children: [
                      for (var i = 0; i < customCats.length; i++) ...[
                        ListTile(
                          leading: Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: customCats[i].color.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              customCats[i].icon,
                              size: 19,
                              color: categoryIconInk(
                                customCats[i].color,
                                theme.brightness,
                              ),
                            ),
                          ),
                          title: Text(
                            customCats[i].name,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                onPressed: () => _showCategoryEditor(
                                  context,
                                  ref,
                                  existing: customCats[i],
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
                                        .deleteCategory(customCats[i].id);
                                    if (!context.mounted) return;
                                    messenger.showSnackBar(
                                      SnackBar(
                                        content: Text(l10n.categoriesDeletedSnack),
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
                        if (i < customCats.length - 1) const Divider(indent: 66),
                      ],
                    ],
                  ),
                ),
              const SizedBox(height: 22),

              SectionHeader(title: l10n.categoriesSystemSection),
              const SizedBox(height: 10),
              Card(
                child: Column(
                  children: [
                    for (var i = 0; i < systemCats.length; i++) ...[
                      ListTile(
                        leading: Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: systemCats[i].color.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            systemCats[i].icon,
                            size: 19,
                            color: categoryIconInk(
                              systemCats[i].color,
                              theme.brightness,
                            ),
                          ),
                        ),
                        title: Text(
                          localizedCategoryName(systemCats[i], l10n),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        trailing: Text(
                          l10n.commonSystemDefault,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: palette.inkMuted,
                          ),
                        ),
                      ),
                      if (i < systemCats.length - 1) const Divider(indent: 66),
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

class _CategoryEditorSheet extends ConsumerStatefulWidget {
  const _CategoryEditorSheet({this.existing});

  final CategoryItem? existing;

  @override
  ConsumerState<_CategoryEditorSheet> createState() =>
      _CategoryEditorSheetState();
}

class _CategoryEditorSheetState extends ConsumerState<_CategoryEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late IconData _selectedIcon;
  late Color _selectedColor;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.existing?.name ?? '');
    _selectedIcon =
        widget.existing?.icon ?? CategoriesScreen._iconOptions.first;
    _selectedColor =
        widget.existing?.color ?? CategoriesScreen._colorOptions.first;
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
        await notifier.addCategory(
          name: _nameController.text,
          icon: _selectedIcon,
          color: _selectedColor,
        );
      } else {
        await notifier.updateCategory(
          id: widget.existing!.id,
          name: _nameController.text,
          icon: _selectedIcon,
          color: _selectedColor,
        );
      }
      if (!mounted) return;
      Navigator.of(context).pop();
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.categoriesSavedSnack)),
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
                          ? l10n.categoriesCreateTitle
                          : l10n.categoriesEditTitle,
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
                  labelText: l10n.categoriesNameLabel,
                  hintText: l10n.categoriesNameHint,
                ),
                validator: (v) => (v ?? '').trim().isEmpty
                    ? l10n.categoriesNameRequired
                    : null,
              ),
              const SizedBox(height: 16),
              Text(
                l10n.categoriesColorLabel,
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var idx = 0;
                      idx < CategoriesScreen._colorOptions.length;
                      idx++)
                    Builder(
                      builder: (context) {
                        final c = CategoriesScreen._colorOptions[idx];
                        final active =
                            c.toARGB32() == _selectedColor.toARGB32();
                        return Semantics(
                          button: true,
                          selected: active,
                          label: '${l10n.categoriesColorLabel} ${idx + 1}',
                          child: Material(
                            color: Colors.transparent,
                            shape: const CircleBorder(),
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: () => setState(() => _selectedColor = c),
                              child: SizedBox(
                                width: 48,
                                height: 48,
                                child: Center(
                                  child: Ink(
                                    width: 34,
                                    height: 34,
                                    decoration: BoxDecoration(
                                      color: c,
                                      shape: BoxShape.circle,
                                      border: active
                                          ? Border.all(
                                              color: palette.inkPrimary,
                                              width: 2.5,
                                            )
                                          : null,
                                    ),
                                    child: active
                                        ? const Icon(
                                            Icons.check_rounded,
                                            size: 18,
                                            color: Colors.white,
                                          )
                                        : null,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                ],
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
                      idx < CategoriesScreen._iconOptions.length;
                      idx++)
                    Builder(
                      builder: (context) {
                        final icon = CategoriesScreen._iconOptions[idx];
                        final active = icon == _selectedIcon;
                        return Semantics(
                          button: true,
                          selected: active,
                          label: '${l10n.categoriesIconLabel} ${idx + 1}',
                          child: Material(
                            color: active
                                ? _selectedColor.withValues(alpha: 0.16)
                                : palette.ledgerWell,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                              side: BorderSide(
                                color: active
                                    ? _selectedColor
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
                                      ? _selectedColor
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
