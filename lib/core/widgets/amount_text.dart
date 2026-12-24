import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';
import '../utils/currency_formatter.dart';

enum AmountTone { neutral, income, expense, transfer }

/// Renders a formatted currency value with tabular figures so columns align cleanly.
class AmountText extends StatelessWidget {
  const AmountText({
    super.key,
    required this.amount,
    required this.currency,
    this.tone = AmountTone.neutral,
    this.showSign = false,
    this.style,
    this.maxLines = 1,
  });

  final double amount;
  final String currency;
  final AmountTone tone;
  final bool showSign;
  final TextStyle? style;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final Color color = switch (tone) {
      AmountTone.income => AppColors.income,
      AmountTone.expense => theme.colorScheme.error,
      AmountTone.transfer => AppColors.transfer,
      AmountTone.neutral => theme.colorScheme.onSurface,
    };

    final effectiveStyle = (style ?? theme.textTheme.titleMedium)?.copyWith(
      color: style?.color ?? color,
      fontWeight: style?.fontWeight ?? FontWeight.w700,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    return Text(
      CurrencyFormatter.format(amount, currency, showSign: showSign),
      style: effectiveStyle,
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
    );
  }
}
