import 'package:flutter/material.dart';
import 'package:muhjaaa/models/doctor_profile_model.dart';
import 'package:muhjaaa/utils/app_colors.dart';

class DoctorStatsRow extends StatelessWidget {
  final DoctorProfile profile;

  const DoctorStatsRow({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16.0),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder.withOpacity(0.5)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
        ],
      ),
      child: IntrinsicHeight(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildStatItem(
              Icons.star_rounded,
              AppColors.primaryRed,
              '${profile.rating}',
              'التقييم',
            ),
            const VerticalDivider(thickness: 1, indent: 8, endIndent: 8),
            _buildStatItem(
              Icons.work_history_rounded,
              AppColors.primaryRed,
              '${profile.experienceYears} سنة',
              'خبرة',
            ),
            const VerticalDivider(thickness: 1, indent: 8, endIndent: 8),
            _buildStatItem(
              Icons.verified_user_rounded,
              AppColors.primaryRed,
              'معتمد',
              'موثوق',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(
    IconData icon,
    Color color,
    String value,
    String label,
  ) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontFamily: 'Cairo',
            fontSize: 14,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.lightGrey,
            fontSize: 12,
            fontFamily: 'Cairo',
          ),
        ),
      ],
    );
  }
}
