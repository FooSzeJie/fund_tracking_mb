import 'package:material_ui/material_ui.dart';
import '../state/finance_ui_provider.dart';
import '../theme/app_colors.dart';

/// Signature Indigo Pocket Book widget: an unbroken proportional color bar inside
/// the monthly header showing how monthly revenue splits across active daily categories
/// and the remaining saved share. Adapts track & saved colors cleanly across Light and Dark.
class AllocationStrip extends StatelessWidget {
  const AllocationStrip({
    super.key,
    required this.revenue,
    required this.totalSpending,
    required this.breakdown,
    this.height = 8,
  });

  final double revenue;
  final double totalSpending;
  final List<CategoryBreakdownEntry> breakdown;
  final double height;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final denom = revenue > totalSpending ? revenue : totalSpending;
    final saved = (revenue - totalSpending).clamp(0.0, double.infinity);

    final trackColor = isDark
        ? Colors.white.withValues(alpha: 0.14)
        : const Color(0xFFCFD9E6);
    final savedColor =
        isDark ? AppColors.savingsDark : AppColors.savingsLight;

    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(height / 2),
        child: Container(
          height: height,
          width: double.infinity,
          color: trackColor,
          child: denom <= 0
              ? const SizedBox.shrink()
              : Row(
                  children: [
                    for (var i = 0; i < breakdown.length; i++) ...[
                      if (breakdown[i].totalAmount > 0)
                        Expanded(
                          flex: (breakdown[i].totalAmount / denom * 1000)
                              .round()
                              .clamp(12, 1000),
                          child: Container(
                            color: breakdown[i].category.color,
                          ),
                        ),
                      if (i < breakdown.length - 1 || saved > 0)
                        const SizedBox(width: 1.5),
                    ],
                    if (saved > 0)
                      Expanded(
                        flex: (saved / denom * 1000).round().clamp(16, 1000),
                        child: Container(color: savedColor),
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}
