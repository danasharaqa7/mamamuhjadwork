// import 'package:muhjaaa/models/my_appointment_model.dart';
// import 'package:muhjaaa/repositories/appointment_repository.dart';
// import 'package:muhjaaa/repositories/failure.dart';
// import 'package:muhjaaa/utils/either.dart';

// class MockAppointmentRepository implements AppointmentRepository {
//   final List<MyAppointment> _appointments = [
//     const MyAppointment(
//       id: 1,
//       doctorName: 'د. سمر خليل',
//       doctorSpecialty: 'أخصائية تغذية',
//       date: '2025-07-15',
//       time: '10:20',
//       doctorId: 1,
//     ),
//     const MyAppointment(
//       id: 2,
//       doctorName: 'د. ريم فؤاد',
//       doctorSpecialty: 'علاج نفسي',
//       date: '2025-07-16',
//       time: '14:00',
//       doctorId: 2,
//     ),
//   ];

//   @override
//   Future<Either<Failure, List<MyAppointment>>>
//   getMyUpcomingAppointments() async {
//     await Future.delayed(const Duration(seconds: 1));
//     return Right(List.from(_appointments)); // Return a copy
//   }

//   @override
//   Future<Either<Failure, void>> deleteAppointment(String appointmentId) async {
//     await Future.delayed(const Duration(milliseconds: 300));
//     final id = int.tryParse(appointmentId);
//     _appointments.removeWhere((apt) => apt.id == id);
//     return const Right(null); // Simulate success
//   }

//   @override
//   Future<Either<Failure, void>> createAppointment({
//     required int doctorId,
//     required DateTime date,
//     required String time,
//   }) async {
//     await Future.delayed(const Duration(seconds: 1));
//     print('Mock booking created for doctor $doctorId');
//     return const Right(null);
//   }
// }
