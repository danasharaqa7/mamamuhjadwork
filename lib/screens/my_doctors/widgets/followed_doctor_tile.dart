// lib/screens/my_doctors/widgets/followed_doctor_tile.dart
import 'package:flutter/material.dart';
import 'package:muhjaaa/models/doctor_profile_model.dart';
import 'package:muhjaaa/routes/app_routes.dart';
import 'package:muhjaaa/utils/app_colors.dart';

class FollowedDoctorTile extends StatelessWidget {
  final DoctorProfile doctor;
  final VoidCallback onUnfollow;

  const FollowedDoctorTile({
    super.key,
    required this.doctor,
    required this.onUnfollow,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    // ✅ --- THE FIX IS HERE --- ✅
    // Create a safe, trimmed version of the URL.
    final String cleanImageUrl = doctor.imageUrl.trim();

    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(
          context,
          AppRoutes.doctorProfile,
          arguments: doctor.id.toString(),
        );
      },
      child: Container(
        color: Colors.transparent,
        padding: const EdgeInsets.only(bottom: 16.0),
        child: Row(
          children: [
            ElevatedButton(
              onPressed: onUnfollow,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.chipBackground,
                foregroundColor: AppColors.primaryRed,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text(
                'إلغاء المتابعة',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
            ),
            const Spacer(),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  doctor.name,
                  style: textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  doctor.specialty,
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.lightGrey,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 16),
            // This CircleAvatar is now safe.
            CircleAvatar(
              radius: 30,
              backgroundColor: AppColors.lightGrey20,
              backgroundImage:
                  cleanImageUrl.isNotEmpty ? NetworkImage(cleanImageUrl) : null,
              child: cleanImageUrl.isEmpty
                  ? const Icon(
                      Icons.person,
                      color: AppColors.lightGrey,
                      size: 30,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
