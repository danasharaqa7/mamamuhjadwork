import 'package:flutter/material.dart';
import 'package:muhjaaa/utils/app_colors.dart';

// ويدجت لزر الفلترة (أطباء / أخصائيين)
class FilterButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onPressed;

  const FilterButton({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: isSelected
              ? AppColors.primaryRed
              : AppColors.unselectedChipBg,
          foregroundColor: isSelected
              ? AppColors.white
              : AppColors.unselectedChipText,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          elevation: isSelected ? 2 : 0,
        ),
        child: Text(label),
      ),
    );
  }
}
