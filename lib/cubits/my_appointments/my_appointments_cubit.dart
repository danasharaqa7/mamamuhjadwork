// lib/cubits/my_appointments/my_appointments_cubit.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:muhjaaa/cubits/my_appointments/my_appointments_state.dart';
import 'package:muhjaaa/repositories/appointment_repository.dart';
import 'package:muhjaaa/models/my_appointment_model.dart'; // Import the model

class MyAppointmentsCubit extends Cubit<MyAppointmentsState> {
  final AppointmentRepository _repository;

  MyAppointmentsCubit(this._repository) : super(MyAppointmentsInitial());

  Future<void> fetchAppointments({required String category}) async {
    if (isClosed) return;
    emit(MyAppointmentsLoading());

    final result = await _repository.getMyAppointments(category: category);

    if (isClosed) return;

    result.fold(
      (failure) => emit(MyAppointmentsFailure(failure.message)),
      (appointments) =>
          emit(MyAppointmentsSuccess(appointments, selectedCategory: category)),
    );
  }

  Future<void> deleteAppointment(int appointmentId) async {
    // Hold onto the current state in case deletion fails.
    final currentState = state;
    if (currentState is! MyAppointmentsSuccess) return;

    // ✅ Optimistic UI update: remove the item from the list immediately.
    final List<MyAppointment> updatedList = List.from(currentState.appointments)
      ..removeWhere((apt) => apt.id == appointmentId);
    emit(MyAppointmentsSuccess(updatedList,
        selectedCategory: currentState.selectedCategory));

    final result = await _repository.deleteAppointment(
      appointmentId.toString(),
    );

    if (isClosed) return;

    // ✅ If the API call fails, emit a failure state and revert the UI.
    result.fold(
      (failure) {
        emit(MyAppointmentsFailure(failure.message));
        // Revert to the original list before the optimistic deletion.
        emit(currentState);
      },
      (success) {
        // On success, do nothing. The UI is already updated.
        // Optionally, show a success snackbar here.
      },
    );
  }
}
