// lib/repositories/appointment_repository.dart

import 'package:muhjaaa/models/my_appointment_model.dart';
import 'package:muhjaaa/repositories/failure.dart';
import 'package:muhjaaa/utils/either.dart';

abstract class AppointmentRepository {
  // ✅ --- تم تعديل هذه الدالة لتستقبل category --- ✅
  Future<Either<Failure, List<MyAppointment>>> getMyAppointments({
    required String category,
  });

  Future<Either<Failure, void>> createAppointment({
    required int doctorId,
    required DateTime date,
    required String time,
  });

  Future<Either<Failure, void>> deleteAppointment(String appointmentId);
}
