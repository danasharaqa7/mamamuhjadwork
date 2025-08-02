// import 'package:muhjaaa/models/doctor_profile_model.dart';
// import 'package:muhjaaa/repositories/doctor_repository.dart';
// import 'package:muhjaaa/repositories/failure.dart';
// import 'package:muhjaaa/utils/either.dart';

// class MockDoctorRepository implements DoctorRepository {
//   final List<DoctorProfile> _followedDoctors = [
//     DoctorProfile(
//       id: '1',
//       name: 'د. زهرة محمد',
//       specialty: 'نسائية وتوليد',
//       imageUrl: 'https://i.pravatar.cc/150?img=11',
//       isVerified: true,
//       experienceYears: 10,
//       rating: 4.8,
//       isFollowed: true,
//       availableDates: [],
//       availableTimes: [],
//       type: 'specialist',
//     ),
//     DoctorProfile(
//       id: '3',
//       name: 'د. أحمد خالد',
//       specialty: 'أخصائي أطفال',
//       imageUrl: 'https://i.pravatar.cc/150?img=13',
//       isVerified: true,
//       experienceYears: 8,
//       rating: 4.5,
//       isFollowed: true,
//       availableDates: [],
//       availableTimes: [],
//       type: 'specialist',
//     ),
//   ];

//   @override
//   Future<Either<Failure, List<DoctorProfile>>> getDoctors({
//     required String category,
//   }) async {
//     await Future.delayed(const Duration(milliseconds: 800));

//     final List<DoctorProfile> doctors = List.generate(
//       10,
//       (index) => DoctorProfile(
//         id: (index + 10).toString(),
//         name: category == 'human' ? 'د. زهرة محمد' : 'د. أحمد خالد',
//         specialty: category == 'human' ? 'نسائية وتوليد' : 'أخصائي أطفال',
//         imageUrl: 'https://i.pravatar.cc/150?img=${index + 10}',
//         isVerified: true,
//         experienceYears: 5 + index,
//         rating: 4.0 + (index / 10),
//         isFollowed: false,
//         availableDates: [],
//         availableTimes: [],
//         type: category,
//       ),
//     );

//     return Right(doctors);
//   }

//   @override
//   Future<Either<Failure, DoctorProfile>> getDoctorProfile(
//     String doctorId,
//   ) async {
//     await Future.delayed(const Duration(milliseconds: 400));
//     return Right(
//       DoctorProfile(
//         id: doctorId,
//         name: 'د. خالد رامي',
//         specialty: 'طبيب أطفال',
//         imageUrl: 'https://i.pravatar.cc/150?img=15',
//         isVerified: true,
//         experienceYears: 12,
//         rating: 4.5,
//         isFollowed: false,
//         availableDates: List.generate(
//           5,
//           (index) => DateTime.now().add(Duration(days: index)),
//         ),
//         availableTimes: const ['10:00 AM', '11:00 AM'],
//         type: 'specialist',
//       ),
//     );
//   }

//   @override
//   Future<Either<Failure, List<DoctorProfile>>> getFollowedDoctors() async {
//     await Future.delayed(const Duration(milliseconds: 600));
//     return Right(_followedDoctors);
//   }

//   @override
//   Future<Either<Failure, void>> unfollowDoctor(String doctorId) async {
//     await Future.delayed(const Duration(milliseconds: 300));
//     _followedDoctors.removeWhere((doc) => doc.id == doctorId);
//     return const Right(null);
//   }

//   @override
//   Future<Either<Failure, void>> followDoctor(String doctorId) async {
//     await Future.delayed(const Duration(milliseconds: 300));
//     // This is a mock, so we just print. In real app, you might add to list.
//     return const Right(null);
//   }
// }
