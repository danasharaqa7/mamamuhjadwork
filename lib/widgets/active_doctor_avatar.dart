// lib/widgets/active_doctor_avatar.dart

import 'package:flutter/material.dart';
import 'package:muhjaaa/utils/app_colors.dart';

class ActiveDoctorAvatar extends StatelessWidget {
  final String imageUrl;
  final String name;

  const ActiveDoctorAvatar({
    super.key,
    required this.imageUrl,
    required this.name,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 12.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            alignment: Alignment.bottomRight,
            children: [
              CircleAvatar(
                radius: 30,
                backgroundImage: NetworkImage(imageUrl),
                backgroundColor: AppColors.lightGrey20,
              ),
              Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: AppColors.onlineIndicator,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.white, width: 2),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            name,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.darkGreyText,
            ),
          )
        ],
      ),
    );
  }
}
