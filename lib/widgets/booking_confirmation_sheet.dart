// lib/widgets/booking_confirmation_sheet.dart

import 'package:flutter/material.dart';
import 'package:muhjaaa/routes/app_routes.dart';
import 'package:muhjaaa/utils/app_colors.dart';

class BookingConfirmationSheet extends StatelessWidget {
  final String? doctorType;

  const BookingConfirmationSheet({super.key, this.doctorType});

  @override
  Widget build(BuildContext context) {
    final bool isSpecialist = doctorType == 'specialist';

    final IconData confirmationIcon = isSpecialist
        ? Icons.videocam_outlined
        : Icons.health_and_safety_outlined;
    final String titleText = isSpecialist
        ? 'تم حجز جلستك عن بعد بنجاح'
        : 'تم حجز موعدك في العيادة بنجاح';
    final String subtitleText = isSpecialist
        ? 'يمكنك إيجاد رابط الجلسة في قسم "مواعيـدي" قبل بدء الموعد.'
        : 'الرجاء التواجد في العيادة في الوقت المحدد. سيصلك تذكير قبل يوم.';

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
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.cardBorder,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 32),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: AppColors.lightPink,
              shape: BoxShape.circle,
            ),
            child: Icon(
              confirmationIcon,
              color: AppColors.primaryRed,
              size: 40,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            titleText,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            subtitleText,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.darkGreyText,
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('تم'),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                // Pop the sheet and then navigate to the appointments screen
                Navigator.of(context).pop();
                Navigator.of(context)
                    .pushReplacementNamed(AppRoutes.appointments);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.searchBarBg,
                foregroundColor: AppColors.darkGreyText,
              ),
              child: const Text('مواعيـدي'),
            ),
          ),
        ],
      ),
    );
  }
}
