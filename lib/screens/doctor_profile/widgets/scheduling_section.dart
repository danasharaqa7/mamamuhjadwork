// lib/screens/doctor_profile/widgets/scheduling_section.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:muhjaaa/cubits/doctor_profile/doctor_profile_cubit.dart';
import 'package:muhjaaa/cubits/doctor_profile/doctor_profile_state.dart';
import 'package:muhjaaa/utils/app_colors.dart';
import 'package:muhjaaa/widgets/selectable_chip.dart';

class SchedulingSection extends StatelessWidget {
  final DoctorProfileSuccess state;
  const SchedulingSection({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<DoctorProfileCubit>();

    // ✅ UI now correctly reads from the new state getters
    final uniqueDates = state.uniqueAvailableDates;
    final slotsForDay = state.slotsForSelectedDate;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        const Text(
          'التاريخ',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            fontFamily: 'Cairo',
          ),
        ),
        const SizedBox(height: 12),
        if (uniqueDates.isEmpty)
          const Center(child: Text('لا يوجد تواريخ متاحة حالياً'))
        else
          SizedBox(
            height: 45,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              reverse: true,
              itemCount: uniqueDates.length,
              itemBuilder: (ctx, index) {
                final date = uniqueDates[index];
                final bool isSelected = date.isAtSameMomentAs(
                  state.selectedDate ?? DateTime(0),
                );

                return SelectableChip(
                  label: '${DateFormat('EEE', 'ar').format(date)} ${date.day}',
                  isSelected: isSelected,
                  onTap: () => cubit.selectDate(date),
                );
              },
            ),
          ),
        const SizedBox(height: 24),
        const Text(
          'ساعات العمل',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            fontFamily: 'Cairo',
          ),
        ),
        const SizedBox(height: 12),
        // ✅ --- THIS LOGIC IS NOW UPDATED TO SHOW DIFFERENT CHIP STYLES --- ✅
        if (slotsForDay.isEmpty)
          const Center(child: Text('لا يوجد أوقات متاحة في هذا اليوم'))
        else
          SizedBox(
            height: 45,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              reverse: true,
              itemCount: slotsForDay.length,
              itemBuilder: (ctx, index) {
                final slot = slotsForDay[index];
                final isBookingSlot = slot.type == DisplaySlotType.booking;

                return SelectableChip(
                  label: slot.time,
                  isSelected: slot.time == state.selectedTime,
                  onTap: () => cubit.selectTime(slot.time),
                  // Add an icon for chat slots
                  icon: isBookingSlot ? null : Icons.chat_bubble_outline,
                  // Use different colors for chat slots
                  selectedColor: isBookingSlot
                      ? AppColors.primaryRed
                      : AppColors.positiveGreen,
                  selectedTextColor: Colors.white,
                );
              },
            ),
          ),
      ],
    );
  }
}
