// lib/screens/appointment_detail/appointment_detail_screen.dart

import 'package:flutter/material.dart';
import 'package:muhjaaa/models/my_appointment_model.dart';
import 'package:muhjaaa/utils/app_colors.dart';
import 'package:url_launcher/url_launcher.dart';

class AppointmentDetailScreen extends StatelessWidget {
  final MyAppointment appointment;

  const AppointmentDetailScreen({super.key, required this.appointment});

  Future<void> _launchURL(BuildContext context, String? url) async {
    if (url != null && await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('لا يمكن فتح الرابط: $url')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تفاصيل الموعد'), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Doctor Info Card
            _buildDoctorInfoCard(),
            const SizedBox(height: 24),
            // Appointment Details Card
            _buildAppointmentDetailsCard(),
            const Spacer(),
            // Join Meeting Button
            ElevatedButton.icon(
              onPressed: appointment.meetLink != null
                  ? () => _launchURL(context, appointment.meetLink)
                  : null,
              icon: const Icon(Icons.videocam_outlined),
              label: const Text('الانضمام للجلسة'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                textStyle: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDoctorInfoCard() {
    // ✅ --- THE FIX IS HERE --- ✅
    // We now use the real image URL from the appointment model.
    final String? imageUrl = appointment.doctorImageUrl?.trim();
    // We create a fallback URL for when the real one isn't available.
    final ImageProvider fallbackImage =
        NetworkImage('https://i.pravatar.cc/150?u=${appointment.doctorId}');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                appointment.doctorName,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                appointment.doctorSpecialty,
                style: const TextStyle(
                  color: AppColors.lightGrey,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(width: 16),
          // The CircleAvatar is now safe.
          CircleAvatar(
            radius: 35,
            backgroundColor: AppColors.lightGrey20,
            backgroundImage: (imageUrl != null && imageUrl.isNotEmpty)
                ? NetworkImage(imageUrl)
                : fallbackImage,
          ),
        ],
      ),
    );
  }

  Widget _buildAppointmentDetailsCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          const Text(
            'تفاصيل الحجز',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const Divider(height: 24),
          _buildDetailRow(
            icon: Icons.calendar_today_outlined,
            title: 'التاريخ',
            value: appointment.date,
          ),
          const SizedBox(height: 16),
          _buildDetailRow(
            icon: Icons.access_time_rounded,
            title: 'الوقت',
            value: appointment.displayTime,
          ),
          const SizedBox(height: 16),
          _buildDetailRow(
            icon: Icons.link,
            title: 'رابط الجلسة',
            value: appointment.meetLink ?? 'لم يتم توفيره',
            isLink: true,
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String title,
    required String value,
    bool isLink = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.left,
            style: TextStyle(
              color: isLink ? Colors.blue : AppColors.darkGreyText,
              fontWeight: FontWeight.w600,
              fontSize: 15,
              decoration: isLink ? TextDecoration.underline : null,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Text(
          title,
          style: const TextStyle(color: AppColors.lightGrey, fontSize: 14),
        ),
        const SizedBox(width: 8),
        Icon(icon, color: AppColors.primaryRed, size: 20),
      ],
    );
  }
}
