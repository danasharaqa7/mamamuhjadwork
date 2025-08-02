import 'package:flutter/material.dart';
import 'package:muhjaaa/models/payment_method_model.dart';
import 'package:muhjaaa/utils/app_colors.dart';

class PaymentMethodTile extends StatelessWidget {
  final PaymentMethod method;
  final bool isSelected;
  final ValueChanged<String> onSelected;

  const PaymentMethodTile({
    super.key,
    required this.method,
    required this.isSelected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onSelected(method.id),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.primaryRed : AppColors.cardBorder,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Icon(method.iconData, color: AppColors.darkGreyText),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  method.title,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                if (method.details != null)
                  Text(
                    method.details!,
                    style: const TextStyle(
                      color: AppColors.lightGrey,
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
            const Spacer(),
            Radio<String>(
              value: method.id,
              groupValue: isSelected ? method.id : null,
              onChanged: (value) => onSelected(value!),
              activeColor: AppColors.primaryRed,
            ),
          ],
        ),
      ),
    );
  }
}
