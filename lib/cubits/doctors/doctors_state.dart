import 'package:equatable/equatable.dart';
import 'package:muhjaaa/models/doctor_profile_model.dart';

abstract class DoctorsState extends Equatable {
  const DoctorsState();
  @override
  List<Object> get props => [];
}

class DoctorsInitial extends DoctorsState {}

class DoctorsLoading extends DoctorsState {}

class DoctorsSuccess extends DoctorsState {
  final List<DoctorProfile> doctors;
  final String selectedCategory;

  const DoctorsSuccess({required this.doctors, required this.selectedCategory});

  @override
  List<Object> get props => [doctors, selectedCategory];
}

class DoctorsFailure extends DoctorsState {
  final String message;
  const DoctorsFailure(this.message);

  @override
  List<Object> get props => [message];
}
