import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:muhjaaa/models/appointment_info_model.dart';

part 'appointments_state.dart';

class AppointmentsCubit extends Cubit<AppointmentsState> {
  AppointmentsCubit() : super(AppointmentsInitial()) {
    fetchAppointments(AppointmentFilter.specialists);
  }

  // ملاحظة: هذا الكود حالياً يستخدم بيانات وهمية (Mock Data)
  // لاحقاً، يجب ربطه بـ AppointmentRepository لجلب البيانات الحقيقية من الـ API
  Future<void> fetchAppointments(AppointmentFilter filter) async {
    if (isClosed) return;
    emit(AppointmentsLoading());

    await Future.delayed(const Duration(milliseconds: 500));

    // Ensure cubit is not closed after delay
    if (isClosed) return;

    try {
      List<AppointmentInfoModel> mockAppointments = [];
      final now = DateTime.now();

      if (filter == AppointmentFilter.specialists) {
        mockAppointments = List.generate(3, (index) {
          final appointmentDay = 15 + index;
          return AppointmentInfoModel(
            id: 'spec_apt_$index',
            doctorName: 'د. سمر خليل',
            specialty: 'أخصائية تغذية',
            startDateTime: DateTime(
              now.year,
              now.month,
              appointmentDay,
              10,
              20,
            ),
            endDateTime: DateTime(now.year, now.month, appointmentDay, 12, 30),
            avatarAsset: 'assets/images/placeholder_doctor_female.png',
            isOnline: true,
            status: AppointmentStatus.upcoming,
          );
        });
      } else if (filter == AppointmentFilter.doctors) {
        mockAppointments = List.generate(2, (index) {
          final appointmentDay = 20 + index;
          return AppointmentInfoModel(
            id: 'doc_apt_$index',
            doctorName: 'د. أحمد ياسين',
            specialty: 'طبيب عام',
            startDateTime: DateTime(now.year, now.month, appointmentDay, 14, 0),
            endDateTime: DateTime(now.year, now.month, appointmentDay, 15, 30),
            avatarAsset: 'assets/images/placeholder_doctor_male.png',
            isOnline: false,
            status: AppointmentStatus.completed,
          );
        });
      }
      emit(
        AppointmentsLoaded(
          appointments: mockAppointments,
          selectedFilter: filter,
        ),
      );
    } catch (e) {
      if (isClosed) return;
      emit(AppointmentsError("Failed to load appointments: ${e.toString()}"));
    }
  }

  void selectFilter(AppointmentFilter filter) {
    if (state is AppointmentsLoaded) {
      final currentState = state as AppointmentsLoaded;
      if (currentState.selectedFilter == filter) {
        return; // No need to refetch for the same filter
      }
    }
    fetchAppointments(filter);
  }

  Future<void> deleteAppointment(String appointmentId) async {
    if (isClosed || state is! AppointmentsLoaded) return;

    final currentState = state as AppointmentsLoaded;
    final updatedList = currentState.appointments
        .where((apt) => apt.id != appointmentId)
        .toList();

    emit(currentState.copyWith(appointments: updatedList));

    // Simulate API call for deletion
    await Future.delayed(const Duration(milliseconds: 300));

    if (isClosed) return;

    // In a real app, handle success/failure here. If failed, revert the state.
    // For now, we assume success.
  }
}
