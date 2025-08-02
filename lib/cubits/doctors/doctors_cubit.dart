import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:muhjaaa/cubits/doctors/doctors_state.dart';
import 'package:muhjaaa/repositories/doctor_repository.dart';

class DoctorsCubit extends Cubit<DoctorsState> {
  final DoctorRepository _doctorRepository;

  DoctorsCubit(this._doctorRepository) : super(DoctorsInitial());

  Future<void> fetchDoctors(String category) async {
    if (isClosed) return;
    emit(DoctorsLoading());

    final result = await _doctorRepository.getDoctors(category: category);

    if (isClosed) return;

    result.fold(
      (failure) => emit(DoctorsFailure(failure.message)),
      (doctors) =>
          emit(DoctorsSuccess(doctors: doctors, selectedCategory: category)),
    );
  }
}
