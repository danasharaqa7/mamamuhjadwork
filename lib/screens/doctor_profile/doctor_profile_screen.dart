// lib/screens/doctor_profile/doctor_profile_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:muhjaaa/cubits/doctor_profile/doctor_profile_cubit.dart';
import 'package:muhjaaa/cubits/doctor_profile/doctor_profile_state.dart';
import 'package:muhjaaa/repositories/appointment_repository.dart';
import 'package:muhjaaa/repositories/doctor_repository.dart';
import 'package:muhjaaa/routes/app_routes.dart';
import 'package:muhjaaa/screens/doctor_profile/widgets/rate_doctor_dialog.dart';
import 'package:muhjaaa/utils/app_colors.dart';
import 'package:muhjaaa/widgets/booking_confirmation_sheet.dart';
import 'widgets/doctor_profile_header.dart';
import 'widgets/doctor_stats_row.dart';
import 'widgets/scheduling_section.dart';

class DoctorProfileScreen extends StatelessWidget {
  final String doctorId;
  const DoctorProfileScreen({super.key, required this.doctorId});

  void _showRatingDialog(BuildContext context, String doctorId) {
    showDialog(
      context: context,
      builder: (_) => BlocProvider.value(
        value: context.read<DoctorProfileCubit>(),
        child: RateDoctorDialog(doctorId: doctorId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => DoctorProfileCubit(
        doctorRepository: context.read<DoctorRepository>(),
        appointmentRepository: context.read<AppointmentRepository>(),
      )..fetchProfile(doctorId),
      child: Scaffold(
        backgroundColor: AppColors.screenBackground,
        body: SafeArea(
          // ✅ THIS IS THE FINAL FIX ✅
          // The listener now checks for the bookingStatus flag.
          child: BlocListener<DoctorProfileCubit, DoctorProfileState>(
            listenWhen: (previous, current) {
              // Only listen if the booking status has changed.
              if (previous is DoctorProfileSuccess &&
                  current is DoctorProfileSuccess) {
                return previous.bookingStatus != current.bookingStatus;
              }
              return true;
            },
            listener: (context, state) async {
              if (state is DoctorProfileSuccess &&
                  state.bookingStatus == BookingStatus.success) {
                final navigator = Navigator.of(context);
                final cubit = context.read<DoctorProfileCubit>();

                final result = await showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (_) => BookingConfirmationSheet(
                    doctorType: state.profile.type,
                  ),
                );

                cubit.fetchProfile(doctorId);

                if (result == true && navigator.mounted) {
                  navigator.pop(true);
                }
              }
              if (state is DoctorProfileFailure) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message, textAlign: TextAlign.right),
                    backgroundColor: AppColors.primaryRed,
                  ),
                );
              }
            },
            // The builder is now much simpler.
            child: BlocBuilder<DoctorProfileCubit, DoctorProfileState>(
              builder: (context, state) {
                if (state is DoctorProfileSuccess) {
                  return _buildProfileBody(context, state);
                }
                if (state is DoctorProfileFailure) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(state.message),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: () => context
                              .read<DoctorProfileCubit>()
                              .fetchProfile(doctorId),
                          child: const Text('إعادة المحاولة'),
                        ),
                      ],
                    ),
                  );
                }
                // This covers the Initial and Loading states.
                return const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.primaryRed,
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileBody(BuildContext context, DoctorProfileSuccess state) {
    final profile = state.profile;
    final bool hasBookingSlots = profile.bookingSlots.isNotEmpty;
    final bool isChatSlotSelected =
        state.selectedSlotType == DisplaySlotType.consultation;

    return Column(
      children: [
        _buildCustomAppBar(context, state),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 16),
                DoctorProfileHeader(profile: profile),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(child: DoctorStatsRow(profile: profile)),
                    const SizedBox(width: 12),
                    InkWell(
                      onTap: () => _showRatingDialog(context, state.profile.id),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 16,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.cardBorder.withAlpha(128),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withAlpha(13),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                        child: const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.star_half_rounded,
                              color: AppColors.primaryRed,
                              size: 28,
                            ),
                            SizedBox(height: 4),
                            Text(
                              'تقييم',
                              style: TextStyle(
                                color: AppColors.darkGreyText,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Cairo',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                if (hasBookingSlots) SchedulingSection(state: state),
                const SizedBox(height: 32),
                _buildActionButtons(context, state),
                if (isChatSlotSelected)
                  const Padding(
                    padding: EdgeInsets.only(top: 8.0),
                    child: Text(
                      'هذا الوقت متاح للدردشة الفورية. استخدم زر الدردشة لبدء المحادثة',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.positiveGreen,
                        fontSize: 13,
                        fontFamily: 'Cairo',
                      ),
                    ),
                  )
                else if (!state.canBookAppointment && hasBookingSlots)
                  const Padding(
                    padding: EdgeInsets.only(top: 8.0),
                    child: Text(
                      'الرجاء اختيار تاريخ ووقت لتفعيل الحجز',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.primaryRed,
                        fontSize: 13,
                        fontFamily: 'Cairo',
                      ),
                    ),
                  ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context, DoctorProfileSuccess state) {
    final bool isChatAvailable = state.isAvailableForChat;

    // Show a loading indicator on the button while booking
    final bool isBooking = state.bookingStatus == BookingStatus.loading;

    void navigateToChat() {
      Navigator.pushNamed(
        context,
        AppRoutes.conversation,
        arguments: {
          'doctorId': int.tryParse(state.profile.id) ?? 0,
          'contactName': state.profile.name,
          'contactImageUrl': state.profile.imageUrl,
        },
      );
    }

    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            icon: isBooking
                ? Container(
                    width: 24,
                    height: 24,
                    padding: const EdgeInsets.all(2.0),
                    child: const CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 3,
                    ),
                  )
                : const Icon(Icons.calendar_month_outlined),
            label: Text(isBooking ? 'جاري الحجز...' : 'حجز موعد'),
            onPressed: state.canBookAppointment && !isBooking
                ? () => context.read<DoctorProfileCubit>().bookAppointment()
                : null,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 56,
          height: 56,
          child: ElevatedButton(
            onPressed: isChatAvailable ? navigateToChat : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: isChatAvailable
                  ? AppColors.appointmentCardTimeBg
                  : AppColors.lightGrey.withAlpha(100),
              foregroundColor: isChatAvailable
                  ? AppColors.primaryRed
                  : AppColors.darkGreyText.withAlpha(150),
              padding: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Icon(Icons.chat_bubble_outline_rounded, size: 24),
          ),
        ),
      ],
    );
  }

  Widget _buildCustomAppBar(BuildContext context, DoctorProfileSuccess state) {
    const String title = 'حساب الطبيب';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(
              Icons.arrow_back_ios,
              color: AppColors.darkGreyText,
              size: 20,
            ),
            onPressed: () => Navigator.of(context).pop(),
          ),
          const Spacer(),
          const Text(
            title,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.darkGreyText,
            ),
            semanticsLabel: title,
          ),
          const Spacer(),
        ],
      ),
    );
  }
}
