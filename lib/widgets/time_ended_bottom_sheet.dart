import 'package:flutter/material.dart';
import 'package:muhjaaa/utils/app_colors.dart';

class TimeEndedBottomSheet extends StatelessWidget {
  const TimeEndedBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24.0),
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag Handle
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.cardBorder,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 24),
          // Icon
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: AppColors.lightPink,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.history_toggle_off,
              color: AppColors.primaryRed,
              size: 40,
            ),
          ),
          const SizedBox(height: 16),
          // Title
          const Text(
            'انتهى وقت الاستشارة',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          // Subtitle
          const Text(
            'يسرنا أنك استخدمت وقتك مع الطبيب بنجاح.\nإذا كنت بحاجة لمزيد من الدعم، يمكنك:',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.darkGreyText,
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 32),
          // Buttons
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                // TODO: Implement time extension logic
              },
              child: const Text('طلب تمديد الوقت'),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                // TODO: Implement choose another doctor logic
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.searchBarBg,
                foregroundColor: AppColors.darkGreyText,
              ),
              child: const Text('اختيار طبيب آخر'),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
