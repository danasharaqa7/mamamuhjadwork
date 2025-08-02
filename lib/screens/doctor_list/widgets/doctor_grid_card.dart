// lib/screens/doctor_list/widgets/doctor_grid_card.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:muhjaaa/cubits/my_appointments/my_appointments_cubit.dart';
import 'package:muhjaaa/models/doctor_profile_model.dart';
import 'package:muhjaaa/routes/app_routes.dart';
import 'package:muhjaaa/utils/app_colors.dart';

class DoctorGridCard extends StatelessWidget {
  final DoctorProfile doctor;

  const DoctorGridCard({super.key, required this.doctor});

  Future<void> _navigateToProfileAndRefresh(BuildContext context) async {
    final bookingSuccess = await Navigator.pushNamed(
      context,
      AppRoutes.doctorProfile,
      arguments: doctor.id,
    );

    if (bookingSuccess == true && context.mounted) {
      context.read<MyAppointmentsCubit>().fetchAppointments(category: 'user');
    }
  }

  void _navigateToConversation(BuildContext context) {
    Navigator.pushNamed(
      context,
      AppRoutes.conversation,
      arguments: {
        'doctorId': int.tryParse(doctor.id) ?? 0,
        'contactName': doctor.name,
        'contactImageUrl': doctor.imageUrl,
      },
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: ElevatedButton(
            onPressed: () => _navigateToProfileAndRefresh(context),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 8),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              textStyle: const TextStyle(
                fontSize: 12,
                fontFamily: 'Cairo',
                fontWeight: FontWeight.bold,
              ),
            ),
            child: const Text('حجز موعد'),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 1,
          child: ElevatedButton(
            onPressed: () => _navigateToConversation(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.appointmentCardTimeBg,
              foregroundColor: AppColors.primaryRed,
              padding: const EdgeInsets.all(8),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Icon(Icons.chat_bubble_outline, size: 16),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    // ✅ --- THE FIX IS HERE --- ✅
    // We create a clean, safe version of the URL to use.
    final String cleanImageUrl = doctor.imageUrl.trim();

    return GestureDetector(
      onTap: () => _navigateToProfileAndRefresh(context),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.cardBorder, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              spreadRadius: 1,
              blurRadius: 5,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              // This CircleAvatar is now safe.
              CircleAvatar(
                radius: 40,
                backgroundColor: AppColors.searchBarBg,
                backgroundImage: cleanImageUrl.isNotEmpty
                    ? NetworkImage(cleanImageUrl)
                    : null,
                child: cleanImageUrl.isEmpty
                    ? const Icon(
                        Icons.person_outline,
                        size: 40,
                        color: AppColors.lightGrey,
                      )
                    : null,
              ),
              const SizedBox(height: 8),
              Column(
                children: [
                  Text(
                    doctor.name,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: AppColors.darkGreyText,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    doctor.specialty,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.lightGrey,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
              const Spacer(),
              _buildActionButtons(context),
            ],
          ),
        ),
      ),
    );
  }
}
