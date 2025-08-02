// lib/widgets/selectable_chip.dart

import 'package:flutter/material.dart';
import 'package:muhjaaa/utils/app_colors.dart';

class SelectableChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  // ✅ --- NEW PROPERTIES ADDED --- ✅
  final IconData? icon;
  final Color? selectedColor;
  final Color? unselectedColor;
  final Color? selectedTextColor;
  final Color? unselectedTextColor;
  // --- END OF ADDITIONS ---

  const SelectableChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.icon,
    this.selectedColor,
    this.unselectedColor,
    this.selectedTextColor,
    this.unselectedTextColor,
  });

  @override
  Widget build(BuildContext context) {
    // ✅ --- LOGIC NOW USES THE NEW PROPERTIES --- ✅
    final bgColor = isSelected
        ? (selectedColor ?? AppColors.primaryRed)
        : (unselectedColor ?? AppColors.searchBarBg);
    final textColor = isSelected
        ? (selectedTextColor ?? AppColors.white)
        : (unselectedTextColor ?? AppColors.darkGreyText);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        margin: const EdgeInsets.only(left: 12),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 16, color: textColor),
                const SizedBox(width: 8),
              ],
              Text(
                label,
                style: TextStyle(
                  color: textColor,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Cairo',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
