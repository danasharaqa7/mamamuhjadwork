// lib/screens/my_appointments/widgets/appointment_list_item.dart
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:muhjaaa/models/my_appointment_model.dart';
import 'package:muhjaaa/routes/app_routes.dart';
import 'package:muhjaaa/utils/app_colors.dart';

class AppointmentListItem extends StatelessWidget {
  final MyAppointment appointment;
  final VoidCallback onDelete;

  const AppointmentListItem({
    super.key,
    required this.appointment,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(
          context,
          AppRoutes.appointmentDetail,
          arguments: appointment,
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              spreadRadius: 1,
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            GestureDetector(
              onTap: onDelete,
              child: Container(
                height: 40,
                width: 60,
                decoration: BoxDecoration(
                  color: AppColors.primaryRed,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                    child: SvgPicture.asset(
                  'assets/icons/trash.svg',
                )),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    appointment.doctorName,
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    appointment.doctorSpecialty,
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                      color: AppColors.lightGrey,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.appointmentCardTimeBg,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      "${appointment.date} - ${appointment.displayTime}",
                      style: const TextStyle(
                        color: AppColors.primaryRed,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            // ✅ THE FIX: This now uses the real image URL from the model.
            // It includes a fallback placeholder if the URL is missing.
            CircleAvatar(
              radius: 35,
              backgroundColor: AppColors.lightGrey20,
              backgroundImage: (appointment.doctorImageUrl != null &&
                      appointment.doctorImageUrl!.isNotEmpty)
                  ? NetworkImage(appointment.doctorImageUrl!)
                  : null,
              child: (appointment.doctorImageUrl == null ||
                      appointment.doctorImageUrl!.isEmpty)
                  ? const Icon(
                      Icons.person,
                      color: AppColors.lightGrey,
                      size: 40,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
