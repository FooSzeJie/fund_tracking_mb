import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';

/// Crisp proportional bar for Travel Group budgets and inline category shares.
/// Smoothly eases on state transitions and shifts tone at warning (>=80%) and overspend (>100%).
class BudgetProgressBar extends StatelessWidget {
  const BudgetProgressBar({
    super.key,
    required this.spent,
    required this.budget,
    this.height = 7,
    this.onDarkHeader = false,
    this.accentColor,
    this.trackColor,
  });

  final double spent;
  final double budget;
  final double height;
  final bool onDarkHeader;
  final Color? accentColor;
  final Color? trackColor;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final ratio = budget <= 0 ? 0.0 : spent / budget;
    final clamped = ratio.clamp(0.0, 1.0);

    final Color barColor;
    if (accentColor != null) {
      barColor = accentColor!;
    } else if (ratio > 1.0) {
      barColor = onDarkHeader ? const Color(0xFFFCA5A5) : palette.expense;
    } else if (ratio >= 0.8) {
      barColor = onDarkHeader ? const Color(0xFFFCD34D) : palette.travel;
    } else {
      barColor = onDarkHeader ? const Color(0xFF2DD4BF) : palette.savings;
    }

    final effectiveTrackColor = trackColor ??
        (onDarkHeader
            ? Colors.white.withValues(alpha: 0.16)
            : palette.ledgerWell);

    final disableMotion = MediaQuery.disableAnimationsOf(context);

    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: Container(
        height: height,
        width: double.infinity,
        color: effectiveTrackColor,
        alignment: Alignment.centerLeft,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(end: clamped),
          duration: disableMotion
              ? Duration.zero
              : const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          builder: (context, value, _) {
            return FractionallySizedBox(
              widthFactor: value,
              child: Container(
                height: height,
                decoration: BoxDecoration(
                  color: barColor,
                  borderRadius: BorderRadius.circular(height),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
