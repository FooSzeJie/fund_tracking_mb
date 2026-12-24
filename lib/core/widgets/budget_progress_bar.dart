import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';

/// Progress bar for travel group budgets and monthly spending limits.
/// Clamps visual fill to 1.0 while shifting color at warning (>=80%) and overspend (>100%).
class BudgetProgressBar extends StatelessWidget {
  const BudgetProgressBar({
    super.key,
    required this.spent,
    required this.budget,
    this.height = 8,
  });

  final double spent;
  final double budget;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ratio = budget <= 0 ? 0.0 : spent / budget;
    final clamped = ratio.clamp(0.0, 1.0);

    final Color barColor;
    if (ratio > 1.0) {
      barColor = theme.colorScheme.error;
    } else if (ratio >= 0.8) {
      barColor = AppColors.warning;
    } else {
      barColor = AppColors.transfer;
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: LinearProgressIndicator(
        value: clamped,
        minHeight: height,
        backgroundColor: theme.colorScheme.surfaceContainerHighest,
        valueColor: AlwaysStoppedAnimation<Color>(barColor),
      ),
    );
  }
}
