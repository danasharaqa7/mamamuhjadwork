import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:muhjaaa/cubits/my_doctors/my_doctors_state.dart';
import 'package:muhjaaa/models/doctor_profile_model.dart';
import 'package:muhjaaa/repositories/doctor_repository.dart';

class MyDoctorsCubit extends Cubit<MyDoctorsState> {
  final DoctorRepository _doctorRepository;

  MyDoctorsCubit(this._doctorRepository) : super(MyDoctorsInitial());

  // ✅ --- تم تعديل هذه الدالة بالكامل لتطبيق الحل الصحيح --- ✅
  Future<void> fetchFollowedDoctors() async {
    emit(MyDoctorsLoading());

    // 1. First, get the list of IDs of followed doctors.
    final idsResult = await _doctorRepository.getFollowedDoctorIds();

    await idsResult.fold(
      (failure) async => emit(MyDoctorsFailure(failure.message)),
      (ids) async {
        if (ids.isEmpty) {
          emit(
            const MyDoctorsLoaded([]),
          ); // Emit empty list if no one is followed
          return;
        }

        // 2. Fetch BOTH human and specialist doctors in parallel.
        final results = await Future.wait([
          _doctorRepository.getDoctors(category: 'human'),
          _doctorRepository.getDoctors(category: 'specialists'),
        ]);

        final humanDoctorsResult = results[0];
        final specialistDoctorsResult = results[1];

        final List<DoctorProfile> allDoctors = [];
        bool hasError = false;
        String errorMessage = '';

        humanDoctorsResult.fold((failure) {
          hasError = true;
          errorMessage = failure.message;
        }, (doctors) => allDoctors.addAll(doctors));

        if (hasError) {
          emit(MyDoctorsFailure(errorMessage));
          return;
        }

        specialistDoctorsResult.fold((failure) {
          hasError = true;
          errorMessage = failure.message;
        }, (doctors) => allDoctors.addAll(doctors));

        if (hasError) {
          emit(MyDoctorsFailure(errorMessage));
          return;
        }

        // 3. Filter the combined list to get only the profiles of followed doctors.
        final followedDoctors = allDoctors
            .where((doctor) => ids.contains(int.tryParse(doctor.id) ?? -1))
            .toList();

        emit(MyDoctorsLoaded(followedDoctors));
      },
    );
  }

  Future<void> unfollowDoctor(String doctorId) async {
    final result = await _doctorRepository.unfollowDoctor(doctorId);
    result.fold(
      (failure) {
        // Optionally, you can emit a failure state to show a snackbar
      },
      (_) => fetchFollowedDoctors(), // Refetch the list on success
    );
  }
}
