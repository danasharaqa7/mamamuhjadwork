// import 'package:flutter/material.dart';
// import 'package:flutter_test/flutter_test.dart';
// import 'package:muhjaaa/main.dart';
// import 'package:muhjaaa/models/baby_info_model.dart';
// import 'package:muhjaaa/models/chat_preview_model.dart';
// import 'package:muhjaaa/models/content_models.dart';
// import 'package:muhjaaa/models/doctor_model.dart';
// import 'package:muhjaaa/models/doctor_profile_model.dart';
// import 'package:muhjaaa/models/experience_post_model.dart';
// import 'package:muhjaaa/models/message_model.dart';
// import 'package:muhjaaa/models/my_appointment_model.dart';
// import 'package:muhjaaa/models/user_model.dart';
// import 'package:muhjaaa/repositories/appointment_repository.dart';
// import 'package:muhjaaa/repositories/auth_repository.dart';
// import 'package:muhjaaa/repositories/chat_repository.dart';
// import 'package:muhjaaa/repositories/child_repository.dart';
// import 'package:muhjaaa/repositories/content_repository.dart';
// import 'package:muhjaaa/repositories/doctor_repository.dart';
// import 'package:muhjaaa/repositories/experience_repository.dart';
// import 'package:muhjaaa/repositories/failure.dart';
// import 'package:muhjaaa/repositories/mock_store_repository.dart';
// import 'package:muhjaaa/services/notification_service.dart';
// import 'package:muhjaaa/utils/either.dart';

// // --- MOCK IMPLEMENTATIONS FOR ALL REPOSITORIES AND SERVICES ---

// class MockAuthRepository implements AuthRepository {
//   @override
//   Future<Either<Failure, UserModel>> checkAuthStatus() async =>
//       const Left(Failure('Not authenticated'));
//   @override
//   Future<Either<Failure, UserModel>> getUserProfile() async =>
//       const Left(Failure('Not authenticated'));
//   @override
//   Future<Either<Failure, UserModel>> login(String u, String p) async =>
//       const Left(Failure('Not authenticated'));
//   @override
//   Future<Either<Failure, void>> logout() async => const Right(null);
//   @override
//   Future<Either<Failure, void>> resetPassword({
//     required String email,
//     required String code,
//     required String newPassword,
//   }) async => const Right(null);
//   @override
//   Future<Either<Failure, void>> sendPasswordResetCode(String email) async =>
//       const Right(null);
//   @override
//   Future<Either<Failure, UserModel>> signup({
//     required String username,
//     required String email,
//     required String password,
//     String? firstName,
//     String? lastName,
//   }) async => const Left(Failure('Not authenticated'));
//   @override
//   Future<Either<Failure, UserModel>> updateUserProfile({
//     required String firstName,
//     required String lastName,
//     required String email,
//   }) async => const Left(Failure('Not authenticated'));
//   @override
//   Future<Either<Failure, void>> deleteUserAccount() async => const Right(null);
// }

// class MockChatRepository implements ChatRepository {
//   @override
//   Future<Either<Failure, List<ChatPreview>>> getChatPreviews() async =>
//       const Right([]);
//   @override
//   Future<Either<Failure, List<Message>>> getMessages({
//     required String conversationId,
//   }) async => const Right([]);
//   @override
//   Future<Either<Failure, Message>> sendMessage({
//     required String conversationId,
//     required String text,
//   }) async => const Left(Failure('Failed'));
// }

// class MockDoctorRepository implements DoctorRepository {
//   @override
//   Future<Either<Failure, void>> followDoctor(String doctorId) async =>
//       const Right(null);
//   @override
//   Future<Either<Failure, DoctorProfile>> getDoctorProfile(
//     String doctorId,
//   ) async => const Left(Failure('Not found'));
//   @override
//   Future<Either<Failure, List<Doctor>>> getDoctors({
//     required DoctorCategory category,
//   }) async => const Right([]);
//   @override
//   Future<Either<Failure, List<Doctor>>> getFollowedDoctors() async =>
//       const Right([]);
//   @override
//   Future<Either<Failure, void>> unfollowDoctor(String doctorId) async =>
//       const Right(null);
// }

// class MockContentRepository implements ContentRepository {
//   @override
//   Future<Either<Failure, ArticleContent>> getArticleDetails(
//     String articleId,
//   ) async => const Left(Failure('Not found'));
//   @override
//   Future<Either<Failure, List<ArticleContent>>> getArticles() async =>
//       const Right([]);
//   @override
//   Future<Either<Failure, CardContent>> getCardDetails(String cardId) async =>
//       const Left(Failure('Not found'));
//   @override
//   Future<Either<Failure, List<CardContent>>> getCards() async =>
//       const Right([]);
//   @override
//   Future<Either<Failure, List<VideoContent>>> getVideos() async =>
//       const Right([]);
// }

// class MockAppointmentRepository implements AppointmentRepository {
//   @override
//   Future<Either<Failure, void>> createAppointment({
//     required int doctorId,
//     required DateTime date,
//     required String time,
//   }) async => const Right(null);
//   @override
//   Future<Either<Failure, void>> deleteAppointment(String appointmentId) async =>
//       const Right(null);
//   @override
//   Future<Either<Failure, List<MyAppointment>>>
//   getMyUpcomingAppointments() async => const Right([]);
// }

// class MockChildRepository implements ChildRepository {
//   @override
//   Future<Either<Failure, void>> createChild(BabyInfoModel childInfo) async =>
//       const Right(null);
//   @override
//   Future<Either<Failure, void>> deleteChild(int childId) async =>
//       const Right(null);
//   @override
//   Future<Either<Failure, BabyInfoModel>> getChildDetails(int childId) async =>
//       const Left(Failure('Not found'));
//   @override
//   Future<Either<Failure, List<BabyInfoModel>>> getChildren() async =>
//       const Right([]);
//   @override
//   Future<Either<Failure, BabyInfoModel>> updateChild(
//     BabyInfoModel childInfo,
//   ) async => const Left(Failure('Not found'));
// }

// class MockExperienceRepository implements ExperienceRepository {
//   @override
//   Future<Either<Failure, List<ExperiencePostModel>>> getApprovedPosts() async =>
//       const Right([]);
//   @override
//   Future<Either<Failure, List<ExperiencePostModel>>> getMyPosts() async =>
//       const Right([]);
//   @override
//   Future<Either<Failure, void>> submitPost({
//     required String title,
//     required String content,
//   }) async => const Right(null);
// }

// class MockNotificationService implements AppNotificationService {
//   @override
//   Future<void> init() async {}
//   @override
//   Future<void> requestPermissions() async {}
//   @override
//   Future<void> scheduleNotification({
//     required int id,
//     required String title,
//     required String body,
//     required DateTime scheduledDate,
//   }) async {}
//   @override
//   Future<void> scheduleDailyReminder() async {}
//   @override
//   Future<void> cancelNotification(int id) async {}
// }

// void main() {
//   testWidgets('App starts without crashing', (WidgetTester tester) async {
//     // Create instances of all mock repositories and services
//     final mockAuthRepository = MockAuthRepository();
//     final mockChatRepository = MockChatRepository();
//     final mockDoctorRepository = MockDoctorRepository();
//     final mockContentRepository = MockContentRepository();
//     final mockAppointmentRepository = MockAppointmentRepository();
//     final mockStoreRepository = MockStoreRepository();
//     final mockChildRepository = MockChildRepository();
//     final mockExperienceRepository = MockExperienceRepository();
//     final mockNotificationService = MockNotificationService();

//     // Build our app and trigger a frame.
//     // Provide all the required repositories to the MyApp widget.
//     await tester.pumpWidget(
//       MyApp(
//         authRepository: mockAuthRepository,
//         chatRepository: mockChatRepository,
//         doctorRepository: mockDoctorRepository,
//         contentRepository: mockContentRepository,
//         appointmentRepository: mockAppointmentRepository,
//         storeRepository: mockStoreRepository,
//         childRepository: mockChildRepository,
//         experienceRepository: mockExperienceRepository,
//         notificationService: mockNotificationService,
//       ),
//     );

//     // At this point, the test verifies that the app can be built with all its
//     // providers without throwing an error.
//     expect(find.byType(MaterialApp), findsOneWidget);
//   });
// }
