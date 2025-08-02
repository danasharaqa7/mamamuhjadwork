import 'package:equatable/equatable.dart';
// ✅ --- تم تغيير الـ import هنا --- ✅
import 'package:muhjaaa/models/doctor_profile_model.dart';

abstract class MyDoctorsState extends Equatable {
  const MyDoctorsState();
  @override
  List<Object> get props => [];
}

class MyDoctorsInitial extends MyDoctorsState {}

class MyDoctorsLoading extends MyDoctorsState {}

class MyDoctorsLoaded extends MyDoctorsState {
  // ✅ --- تم تغيير النوع هنا --- ✅
  final List<DoctorProfile> doctors;
  const MyDoctorsLoaded(this.doctors);
  @override
  List<Object> get props => [doctors];
}

class MyDoctorsFailure extends MyDoctorsState {
  final String message;
  const MyDoctorsFailure(this.message);
  @override
  List<Object> get props => [message];
}
