import 'package:material_ui/material_ui.dart';
import '../l10n/l10n_extensions.dart';
import '../theme/app_colors.dart';

/// Immutable option item displayed inside [showSearchableOptionSheet].
class SearchableOption<T> {
  const SearchableOption({
    required this.value,
    required this.label,
    this.searchTerms = '',
    required this.icon,
    this.iconColor,
    this.iconBackground,
  });

  final T value;
  final String label;
  final String searchTerms;
  final IconData icon;
  final Color? iconColor;
  final Color? iconBackground;
}

/// Compact outlined option field styled identically to Material 3 form inputs.
/// Keeps forms concise regardless of how many custom categories or payment methods exist.
class SearchableOptionField extends StatelessWidget {
  const SearchableOptionField({
    super.key,
    required this.label,
    required this.valueLabel,
    required this.icon,
    this.iconColor,
    this.iconBackground,
    required this.onTap,
  });

  final String label;
  final String valueLabel;
  final IconData icon;
  final Color? iconColor;
  final Color? iconBackground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.palette;

    return Semantics(
      button: true,
      label: '$label: $valueLabel',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: label,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 32),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: iconBackground ?? palette.ledgerWell,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      icon,
                      size: 17,
                      color: iconColor ?? palette.inkPrimary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      valueLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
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
      ),
    );
  }
}

/// Opens a searchable modal bottom sheet for choosing from a potentially large
/// list of options. Returns `({T value})` when an option is chosen, or `null`
/// when dismissed (safely distinguishing dismissal from selecting a `null` value).
Future<({T value})?> showSearchableOptionSheet<T>(
  BuildContext context, {
  required String title,
  required String searchHint,
  required List<SearchableOption<T>> options,
  required T selectedValue,
}) {
  return showModalBottomSheet<({T value})>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _SearchableOptionSheet<T>(
      title: title,
      searchHint: searchHint,
      options: options,
      selectedValue: selectedValue,
    ),
  );
}

class _SearchableOptionSheet<T> extends StatefulWidget {
  const _SearchableOptionSheet({
    required this.title,
    required this.searchHint,
    required this.options,
    required this.selectedValue,
  });

  final String title;
  final String searchHint;
  final List<SearchableOption<T>> options;
  final T selectedValue;

  @override
  State<_SearchableOptionSheet<T>> createState() =>
      _SearchableOptionSheetState<T>();
}

class _SearchableOptionSheetState<T> extends State<_SearchableOptionSheet<T>> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.palette;
    final l10n = context.l10n;
    final query = _searchController.text.trim().toLowerCase();
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.78;

    final filtered = query.isEmpty
        ? widget.options
        : widget.options.where((opt) {
            return opt.label.toLowerCase().contains(query) ||
                opt.searchTerms.toLowerCase().contains(query);
          }).toList();

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 12),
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
                      widget.title,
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
              const SizedBox(height: 10),
              TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: widget.searchHint,
                  prefixIcon: const Icon(Icons.search_rounded, size: 20),
                  suffixIcon: query.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                          icon: const Icon(Icons.close_rounded, size: 19),
                          tooltip: l10n.clearSearchTooltip,
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 12),
              Flexible(
                child: filtered.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.symmetric(vertical: 28),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.search_off_rounded,
                              size: 32,
                              color: palette.inkMuted,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              l10n.pickerNoMatches,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: palette.inkMuted,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            if (query.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              TextButton(
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() {});
                                },
                                child: Text(l10n.clearSearchTooltip),
                              ),
                            ],
                          ],
                        ),
                      )
                    : Card(
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: filtered.length,
                          separatorBuilder: (_, _) =>
                              const Divider(indent: 62),
                          itemBuilder: (context, index) {
                            final opt = filtered[index];
                            final selected = opt.value == widget.selectedValue;
                            return ListTile(
                              selected: selected,
                              selectedTileColor: theme
                                  .colorScheme.primaryContainer
                                  .withValues(alpha: 0.45),
                              leading: Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color:
                                      opt.iconBackground ?? palette.ledgerWell,
                                  borderRadius: BorderRadius.circular(9),
                                ),
                                child: Icon(
                                  opt.icon,
                                  size: 18,
                                  color: opt.iconColor ?? palette.inkPrimary,
                                ),
                              ),
                              title: Text(
                                opt.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: selected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                              ),
                              trailing: selected
                                  ? Icon(
                                      Icons.check_rounded,
                                      size: 20,
                                      color: theme.colorScheme.primary,
                                    )
                                  : null,
                              onTap: () => Navigator.of(context)
                                  .pop((value: opt.value)),
                            );
                          },
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Opens a searchable multi-select modal bottom sheet for choosing one or more
/// options (e.g. multiple categories or multiple payment methods at once).
/// Returns the chosen `Set<T>` when applied (empty set means "All / no filter"),
/// or `null` when dismissed without applying.
Future<Set<T>?> showSearchableMultiOptionSheet<T>(
  BuildContext context, {
  required String title,
  required String searchHint,
  required List<SearchableOption<T>> options,
  required Set<T> selectedValues,
}) {
  return showModalBottomSheet<Set<T>>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _SearchableMultiOptionSheet<T>(
      title: title,
      searchHint: searchHint,
      options: options,
      initialSelected: selectedValues,
    ),
  );
}

class _SearchableMultiOptionSheet<T> extends StatefulWidget {
  const _SearchableMultiOptionSheet({
    required this.title,
    required this.searchHint,
    required this.options,
    required this.initialSelected,
  });

  final String title;
  final String searchHint;
  final List<SearchableOption<T>> options;
  final Set<T> initialSelected;

  @override
  State<_SearchableMultiOptionSheet<T>> createState() =>
      _SearchableMultiOptionSheetState<T>();
}

class _SearchableMultiOptionSheetState<T>
    extends State<_SearchableMultiOptionSheet<T>> {
  final _searchController = TextEditingController();
  late Set<T> _selected;

  @override
  void initState() {
    super.initState();
    _selected = Set<T>.from(widget.initialSelected);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggle(T value) {
    setState(() {
      if (_selected.contains(value)) {
        _selected.remove(value);
      } else {
        _selected.add(value);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.palette;
    final l10n = context.l10n;
    final query = _searchController.text.trim().toLowerCase();
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.80;

    final filtered = query.isEmpty
        ? widget.options
        : widget.options.where((opt) {
            return opt.label.toLowerCase().contains(query) ||
                opt.searchTerms.toLowerCase().contains(query);
          }).toList();

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 12),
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
                      widget.title,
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
              const SizedBox(height: 10),
              TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: widget.searchHint,
                  prefixIcon: const Icon(Icons.search_rounded, size: 20),
                  suffixIcon: query.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                          icon: const Icon(Icons.close_rounded, size: 19),
                          tooltip: l10n.clearSearchTooltip,
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 12),
              Flexible(
                child: filtered.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.symmetric(vertical: 28),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.search_off_rounded,
                              size: 32,
                              color: palette.inkMuted,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              l10n.pickerNoMatches,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: palette.inkMuted,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            if (query.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              TextButton(
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() {});
                                },
                                child: Text(l10n.clearSearchTooltip),
                              ),
                            ],
                          ],
                        ),
                      )
                    : Card(
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: filtered.length,
                          separatorBuilder: (_, _) =>
                              const Divider(indent: 62),
                          itemBuilder: (context, index) {
                            final opt = filtered[index];
                            final selected = _selected.contains(opt.value);
                            return ListTile(
                              selected: selected,
                              selectedTileColor: theme
                                  .colorScheme.primaryContainer
                                  .withValues(alpha: 0.45),
                              leading: Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color:
                                      opt.iconBackground ?? palette.ledgerWell,
                                  borderRadius: BorderRadius.circular(9),
                                ),
                                child: Icon(
                                  opt.icon,
                                  size: 18,
                                  color: opt.iconColor ?? palette.inkPrimary,
                                ),
                              ),
                              title: Text(
                                opt.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: selected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                              ),
                              trailing: Icon(
                                selected
                                    ? Icons.check_box_rounded
                                    : Icons.check_box_outline_blank_rounded,
                                size: 22,
                                color: selected
                                    ? theme.colorScheme.primary
                                    : palette.inkMuted,
                              ),
                              onTap: () => _toggle(opt.value),
                            );
                          },
                        ),
                      ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      key: const ValueKey('multi_picker_clear_btn'),
                      onPressed: () => setState(() => _selected.clear()),
                      child: Text(l10n.pickerClearAll),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: FilledButton(
                      key: const ValueKey('multi_picker_apply_btn'),
                      onPressed: () =>
                          Navigator.of(context).pop(Set<T>.from(_selected)),
                      child: Text(
                        _selected.isEmpty
                            ? l10n.pickerApply
                            : l10n.pickerApplyCount(_selected.length),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
