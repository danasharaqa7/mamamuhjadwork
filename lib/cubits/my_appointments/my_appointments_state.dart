import 'package:equatable/equatable.dart';
import 'package:muhjaaa/models/my_appointment_model.dart';

abstract class MyAppointmentsState extends Equatable {
  const MyAppointmentsState();
  @override
  List<Object> get props => [];
}

class MyAppointmentsInitial extends MyAppointmentsState {}

class MyAppointmentsLoading extends MyAppointmentsState {}

class MyAppointmentsSuccess extends MyAppointmentsState {
  final List<MyAppointment> appointments;
  final String selectedCategory;

  const MyAppointmentsSuccess(
    this.appointments, {
    required this.selectedCategory,
  });

  @override
  List<Object> get props => [appointments, selectedCategory];
}

class MyAppointmentsFailure extends MyAppointmentsState {
  final String message;
  const MyAppointmentsFailure(this.message);
  @override
  List<Object> get props => [message];
}
