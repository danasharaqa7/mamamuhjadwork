import 'package:flutter/material.dart';
import 'package:muhjaaa/utils/app_colors.dart';

class CouponInputField extends StatelessWidget {
  const CouponInputField({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // The Apply Button

        // The Text Field
        Expanded(
          child: SizedBox(
            height: 50,
            child: TextField(
              textAlign: TextAlign.right,
              decoration: InputDecoration(
                hintText: 'ادخل كود الخصم',
                hintStyle: const TextStyle(color: AppColors.lightGrey),
                filled: true,
                fillColor: AppColors.searchBarBg,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        SizedBox(
          width: 50,
          height: 50,
          child: ElevatedButton(
            onPressed: () {
              // TODO: Apply Coupon Logic
            },
            style: ElevatedButton.styleFrom(
              shape: const CircleBorder(),
              padding: EdgeInsets.zero,
              backgroundColor: AppColors.primaryRed,
            ),
            child: const Icon(Icons.arrow_forward, color: AppColors.white),
          ),
        ),
      ],
    );
  }
}
