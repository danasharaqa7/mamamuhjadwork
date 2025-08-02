import 'package:muhjaaa/models/doctor_profile_model.dart';
import 'package:muhjaaa/repositories/failure.dart';
import 'package:muhjaaa/utils/either.dart';

abstract class DoctorRepository {
  Future<Either<Failure, List<DoctorProfile>>> getDoctors({
    required String category,
  });
  Future<Either<Failure, DoctorProfile>> getDoctorProfile(String doctorId);
  Future<Either<Failure, List<int>>> getFollowedDoctorIds();
  Future<Either<Failure, void>> followDoctor(String doctorId);
  Future<Either<Failure, void>> unfollowDoctor(String doctorId);
  Future<Either<Failure, void>> rateDoctor({
    required String doctorId,
    required double rating,
    required String comment,
  });
}
