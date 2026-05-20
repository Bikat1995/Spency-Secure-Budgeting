import 'package:flutter/material.dart';
import '../../../../app/theme/colors.dart';

class BudgetProgressBar extends StatelessWidget {
  final double spentAmount;
  final double totalBudget;

  const BudgetProgressBar({
    super.key, 
    required this.spentAmount, 
    required this.totalBudget
  });

  @override
  Widget build(BuildContext context) {
    final double ratio = totalBudget == 0 ? 0 : (spentAmount / totalBudget).clamp(0.0, 1.0);
    final bool isOverBudget = spentAmount > totalBudget;
    final bool isNearingLimit = ratio >= 0.8 && !isOverBudget;

    Color progressColor = AppColors.accentBlue;
    if (isOverBudget) {
      progressColor = AppColors.dangerRed;
    } else if (isNearingLimit) {
      progressColor = AppColors.warningAmber;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 8,
            valueColor: AlwaysStoppedAnimation<Color>(progressColor),
            backgroundColor: AppColors.borderSoft,
          ),
        ),
      ],
    );
  }
}
