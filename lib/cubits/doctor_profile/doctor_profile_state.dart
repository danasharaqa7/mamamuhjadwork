// lib/cubits/doctor_profile/doctor_profile_state.dart

import 'package:equatable/equatable.dart' as equatable;
import 'package:intl/intl.dart';
import 'package:muhjaaa/models/doctor_profile_model.dart';

enum DisplaySlotType { booking, consultation }

// ✅ ADDED: A status enum specifically for the booking action.
enum BookingStatus { initial, loading, success, failure }

class DisplaySlot extends equatable.Equatable {
  final String time;
  final DisplaySlotType type;

  const DisplaySlot({required this.time, required this.type});

  @override
  List<Object?> get props => [time, type];
}

abstract class DoctorProfileState extends equatable.Equatable {
  const DoctorProfileState();
  @override
  List<Object?> get props => [];
}

class DoctorProfileInitial extends DoctorProfileState {}

class DoctorProfileRatingSuccess extends DoctorProfileState {}

class DoctorProfileLoading extends DoctorProfileState {}

// ⛔️ REMOVED: The separate BookingSuccess state is no longer needed.
// class DoctorProfileBookingSuccess extends DoctorProfileState {}

class DoctorProfileSuccess extends DoctorProfileState {
  final DoctorProfile profile;
  final DateTime? selectedDate;
  final String? selectedTime;
  // ✅ ADDED: The booking status is now part of the main success state.
  final BookingStatus bookingStatus;

  DisplaySlotType? get selectedSlotType {
    if (selectedTime == null) return null;
    final slot = slotsForSelectedDate.where((s) => s.time == selectedTime);
    if (slot.isNotEmpty) {
      return slot.first.type;
    }
    return null;
  }

  List<DateTime> get uniqueAvailableDates {
    final allSlots = [...profile.bookingSlots, ...profile.consultationSlots];
    if (allSlots.isEmpty) return [];
    final dateStrings = allSlots.map((slot) => slot.date).toSet();
    return dateStrings.map((s) => DateTime.parse(s)).toList()..sort();
  }

  List<DisplaySlot> get slotsForSelectedDate {
    if (selectedDate == null) return [];
    final formattedSelectedDate = DateFormat(
      'yyyy-MM-dd',
    ).format(selectedDate!);

    final bookingDisplaySlots = profile.bookingSlots
        .where((slot) => slot.date == formattedSelectedDate)
        .map(
          (slot) => DisplaySlot(time: slot.time, type: DisplaySlotType.booking),
        );

    final consultationDisplaySlots = profile.consultationSlots
        .where((slot) => slot.date == formattedSelectedDate)
        .map(
          (slot) =>
              DisplaySlot(time: slot.time, type: DisplaySlotType.consultation),
        );

    final combined = [...bookingDisplaySlots, ...consultationDisplaySlots];
    combined.sort((a, b) => a.time.compareTo(b.time));
    return combined;
  }

  bool get isAvailableForChat {
    if (profile.consultationSlots.isEmpty) return false;
    final todayString = DateFormat('yyyy-MM-dd').format(DateTime.now());
    return profile.consultationSlots.any((slot) => slot.date == todayString);
  }

  bool get canBookAppointment {
    if (selectedTime == null) return false;
    return selectedSlotType == DisplaySlotType.booking;
  }

  const DoctorProfileSuccess({
    required this.profile,
    this.selectedDate,
    this.selectedTime,
    // ✅ Initialize with the 'initial' status.
    this.bookingStatus = BookingStatus.initial,
  });

  @override
  List<Object?> get props => [
        profile,
        selectedDate,
        selectedTime,
        selectedSlotType,
        bookingStatus, // Add to props for state comparison
      ];

  DoctorProfileSuccess copyWith({
    DoctorProfile? profile,
    DateTime? selectedDate,
    bool clearDate = false,
    String? selectedTime,
    bool clearTime = false,
    BookingStatus? bookingStatus, // Allow updating the booking status
  }) {
    return DoctorProfileSuccess(
      profile: profile ?? this.profile,
      selectedDate: clearDate ? null : selectedDate ?? this.selectedDate,
      selectedTime: clearTime ? null : selectedTime ?? this.selectedTime,
      bookingStatus: bookingStatus ?? this.bookingStatus,
    );
  }
}

class DoctorProfileFailure extends DoctorProfileState {
  final String message;
  const DoctorProfileFailure(this.message);
  @override
  List<Object> get props => [message];
}
