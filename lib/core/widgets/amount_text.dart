import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';
import '../utils/currency_formatter.dart';

enum AmountTone { neutral, savings, expense, fx, onHeader }

/// Renders a formatted currency figure with tabular numerals and explicit ISO currency
/// semantics so screen readers pronounce JPY/SGD/MYR accurately in both EN and ZH.
class AmountText extends StatelessWidget {
  const AmountText({
    super.key,
    required this.amount,
    required this.currency,
    this.tone = AmountTone.neutral,
    this.color,
    this.showSign = false,
    this.style,
    this.maxLines = 1,
    this.textAlign,
  });

  final double amount;
  final String currency;
  final AmountTone tone;
  final Color? color;
  final bool showSign;
  final TextStyle? style;
  final int maxLines;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.palette;

    final Color resolvedColor = color ??
        switch (tone) {
          AmountTone.savings => palette.savings,
          AmountTone.expense => palette.expense,
          AmountTone.fx => palette.fx,
          AmountTone.onHeader => palette.headerOnSurface,
          AmountTone.neutral => style?.color ?? palette.inkPrimary,
        };

    final effectiveStyle = (style ?? theme.textTheme.titleMedium)?.copyWith(
      color: resolvedColor,
      fontWeight: style?.fontWeight ?? FontWeight.w700,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    final formatted = CurrencyFormatter.format(
      amount,
      currency,
      showSign: showSign,
    );
    final decimals = currency == 'JPY' ? 0 : 2;
    final absNum = amount.abs().toStringAsFixed(decimals);
    final spoken = amount < 0 ? '-$absNum $currency' : '$absNum $currency';

    return Text(
      formatted,
      semanticsLabel: spoken,
      style: effectiveStyle,
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
      textAlign: textAlign,
    );
  }
}
