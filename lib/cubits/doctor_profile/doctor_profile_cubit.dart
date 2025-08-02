// lib/cubits/doctor_profile/doctor_profile_cubit.dart

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:muhjaaa/cubits/doctor_profile/doctor_profile_state.dart';
import 'package:muhjaaa/repositories/appointment_repository.dart';
import 'package:muhjaaa/repositories/doctor_repository.dart';

class DoctorProfileCubit extends Cubit<DoctorProfileState> {
  final DoctorRepository _doctorRepository;
  final AppointmentRepository _appointmentRepository;

  DoctorProfileCubit({
    required DoctorRepository doctorRepository,
    required AppointmentRepository appointmentRepository,
  })  : _doctorRepository = doctorRepository,
        _appointmentRepository = appointmentRepository,
        super(DoctorProfileInitial());

  Future<void> bookAppointment() async {
    if (isClosed || state is! DoctorProfileSuccess) return;

    final currentState = state as DoctorProfileSuccess;
    if (currentState.selectedTime == null ||
        currentState.selectedDate == null) {
      debugPrint("Booking failed: Time or Date is null.");
      return;
    }

    final doctorId = int.tryParse(currentState.profile.id);
    if (doctorId == null) {
      emit(const DoctorProfileFailure("معرف الطبيب غير صحيح."));
      emit(currentState);
      return;
    }

    // ✅ Set status to loading before making the API call.
    emit(currentState.copyWith(bookingStatus: BookingStatus.loading));

    final result = await _appointmentRepository.createAppointment(
      doctorId: doctorId,
      date: currentState.selectedDate!,
      time: currentState.selectedTime!,
    );

    if (isClosed) return;

    result.fold(
      (failure) {
        debugPrint(" Cubit: Booking FAILED with message: ${failure.message}");
        // ✅ On failure, emit a failure status and show the error.
        emit(currentState.copyWith(
          bookingStatus: BookingStatus.failure,
        ));
        // We also emit a general failure state for the snackbar to catch.
        emit(DoctorProfileFailure(failure.message));
      },
      (success) {
        debugPrint(" Cubit: Booking SUCCEEDED. Emitting success status.");
        // ✅ On success, just update the status flag. The UI will react to this.
        emit(currentState.copyWith(bookingStatus: BookingStatus.success));
      },
    );
  }

  Future<void> fetchProfile(String doctorId) async {
    if (isClosed) return;
    emit(DoctorProfileLoading());
    final result = await _doctorRepository.getDoctorProfile(doctorId);

    if (isClosed) return;
    result.fold((failure) => emit(DoctorProfileFailure(failure.message)), (
      profile,
    ) {
      final initialDate = profile.bookingSlots.isNotEmpty
          ? DateTime.parse(profile.bookingSlots.first.date)
          : null;

      emit(DoctorProfileSuccess(profile: profile, selectedDate: initialDate));
    });
  }

  void selectDate(DateTime date) {
    if (isClosed || state is! DoctorProfileSuccess) return;
    final currentState = state as DoctorProfileSuccess;
    emit(currentState.copyWith(selectedDate: date, clearTime: true));
  }

  void selectTime(String time) {
    if (isClosed || state is! DoctorProfileSuccess) return;
    final currentState = state as DoctorProfileSuccess;
    emit(currentState.copyWith(selectedTime: time));
  }

  Future<void> submitRating({
    required String doctorId,
    required double rating,
    required String comment,
  }) async {
    final result = await _doctorRepository.rateDoctor(
      doctorId: doctorId,
      rating: rating,
      comment: comment,
    );

    if (isClosed) return;

    result.fold(
      (failure) {
        emit(DoctorProfileFailure(failure.message));
        if (state is DoctorProfileFailure) {
          fetchProfile(doctorId);
        }
      },
      (_) {
        emit(DoctorProfileRatingSuccess());
        fetchProfile(doctorId);
      },
    );
  }

  Future<void> toggleFollow() async {
    if (isClosed || state is! DoctorProfileSuccess) return;
    final currentState = state as DoctorProfileSuccess;
    final currentProfile = currentState.profile;
    final originalFollowedState = currentProfile.isFollowed;

    final updatedProfile = currentProfile.copyWith(
      isFollowed: !originalFollowedState,
    );
    emit(currentState.copyWith(profile: updatedProfile));

    final result = originalFollowedState
        ? await _doctorRepository.unfollowDoctor(currentProfile.id)
        : await _doctorRepository.followDoctor(currentProfile.id);

    if (isClosed) return;

    result.fold((failure) {
      emit(DoctorProfileFailure(failure.message));
      emit(currentState.copyWith(profile: currentProfile));
    }, (success) {});
  }
}
