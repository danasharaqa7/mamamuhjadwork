// lib/screens/doctor_profile/widgets/doctor_profile_header.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:muhjaaa/cubits/doctor_profile/doctor_profile_cubit.dart';
import 'package:muhjaaa/models/doctor_profile_model.dart';
import 'package:muhjaaa/utils/app_colors.dart';

class DoctorProfileHeader extends StatelessWidget {
  final DoctorProfile profile;

  const DoctorProfileHeader({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          height: 45,
          child: ElevatedButton(
            onPressed: () => context.read<DoctorProfileCubit>().toggleFollow(),
            style: ElevatedButton.styleFrom(
              backgroundColor: profile.isFollowed
                  ? AppColors.lightGrey20
                  : AppColors.primaryRed,
              foregroundColor: profile.isFollowed
                  ? AppColors.darkGreyText
                  : AppColors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              textStyle: const TextStyle(
                fontFamily: 'Cairo',
                fontWeight: FontWeight.bold,
              ),
            ),
            child: Text(profile.isFollowed ? 'إلغاء المتابعة' : 'متابعة'),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                profile.name,
                textAlign: TextAlign.end,
                style: const TextStyle(
                  fontSize: 18,
                  color: AppColors.primaryRed,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Cairo',
                ),
              ),
              Text(
                profile.specialty,
                textAlign: TextAlign.end,
                style: const TextStyle(
                  color: AppColors.darkGreyText,
                  fontSize: 14,
                  fontFamily: 'Cairo',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 20),
        Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(25),
                color: AppColors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withAlpha(60),
                    blurRadius: 10,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(25.0),
                child: Image.network(
                  profile.imageUrl.trim(), // ✅ THE FIX
                  width: 90,
                  height: 90,
                  fit: BoxFit.cover,
                  errorBuilder: (ctx, err, st) =>
                      const Icon(Icons.person, size: 90),
                ),
              ),
            ),
            if (profile.isVerified)
              Positioned(
                top: 4,
                right: 4,
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: AppColors.onlineIndicator,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.white, width: 2),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
