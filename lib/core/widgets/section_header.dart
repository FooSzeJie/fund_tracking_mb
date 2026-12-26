import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';

/// Section heading row with optional trailing action button or quiet caption.
/// Stacks the trailing hint cleanly under the heading at large accessibility font scales.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.trailingHint,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? trailingHint;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.palette;
    final largeText = MediaQuery.textScalerOf(context).scale(1.0) > 1.15;

    final titleStyle = theme.textTheme.titleMedium?.copyWith(
      fontWeight: FontWeight.w700,
      letterSpacing: -0.2,
      color: palette.inkPrimary,
    );

    if (largeText && trailingHint != null && actionLabel == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(title, style: titleStyle),
          ),
          const SizedBox(height: 2),
          Text(
            trailingHint!,
            style: theme.textTheme.bodySmall?.copyWith(
              color: palette.inkMuted,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Flexible(
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: titleStyle,
              maxLines: largeText ? 2 : 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        if (actionLabel != null && onAction != null) ...[
          const SizedBox(width: 8),
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              minimumSize: const Size(48, 48),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            ),
            child: Text(actionLabel!),
          ),
        ] else if (trailingHint != null) ...[
          const SizedBox(width: 12),
          Flexible(
            flex: 0,
            child: Text(
              trailingHint!,
              textAlign: TextAlign.end,
              style: theme.textTheme.bodySmall?.copyWith(
                color: palette.inkMuted,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ],
    );
  }
}
