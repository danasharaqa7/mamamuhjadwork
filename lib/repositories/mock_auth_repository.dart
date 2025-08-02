// import 'package:muhjaaa/models/user_model.dart';
// import 'package:muhjaaa/repositories/auth_repository.dart';
// import 'package:muhjaaa/repositories/failure.dart';
// import 'package:muhjaaa/utils/either.dart';

// class MockAuthRepository implements AuthRepository {
//   bool _isAuthenticated = false;
//   UserModel? _currentUser;

//   @override
//   Future<Either<Failure, UserModel>> checkAuthStatus() async {
//     await Future.delayed(const Duration(seconds: 2));
//     if (_isAuthenticated && _currentUser != null) {
//       return Right<Failure, UserModel>(_currentUser!);
//     } else {
//       return const Left<Failure, UserModel>(
//         Failure('User is not authenticated'),
//       );
//     }
//   }

//   @override
//   Future<Either<Failure, UserModel>> login(
//     String username,
//     String password,
//   ) async {
//     await Future.delayed(const Duration(seconds: 1));
//     if (username == 'test@test.com' && password == '123456') {
//       _isAuthenticated = true;
//       _currentUser = const UserModel(
//         id: 'user_1',
//         username: 'testuser',
//         email: 'test@test.com',
//         firstName: 'Test',
//         lastName: 'User',
//         accessToken: 'mock-jwt-token-for-login-xyz', // تم التعديل هنا
//         refreshToken: 'mock-refresh-token', // تم التعديل هنا
//       );
//       return Right<Failure, UserModel>(_currentUser!);
//     }
//     return const Left<Failure, UserModel>(Failure('Invalid credentials'));
//   }

//   @override
//   Future<Either<Failure, UserModel>> signup({
//     required String username,
//     required String email,
//     required String password,
//     String? firstName,
//     String? lastName,
//   }) async {
//     await Future.delayed(const Duration(seconds: 1));
//     _isAuthenticated = true;
//     _currentUser = UserModel(
//       id: 'user_2',
//       username: username,
//       email: email,
//       firstName: firstName,
//       lastName: lastName,
//       accessToken: 'mock-jwt-token-for-signup-abc', // تم التعديل هنا
//       refreshToken: 'mock-refresh-token', // تم التعديل هنا
//     );
//     return Right<Failure, UserModel>(_currentUser!);
//   }

//   @override
//   Future<Either<Failure, void>> logout() async {
//     await Future.delayed(const Duration(milliseconds: 500));
//     _isAuthenticated = false;
//     _currentUser = null;
//     return const Right<Failure, void>(null);
//   }

//   @override
//   Future<Either<Failure, void>> resetPassword({
//     required String email,
//     required String code,
//     required String newPassword,
//   }) {
//     // TODO: implement resetPassword
//     throw UnimplementedError();
//   }

//   @override
//   Future<Either<Failure, void>> sendPasswordResetCode(String email) {
//     // TODO: implement sendPasswordResetCode
//     throw UnimplementedError();
//   }

//   @override
//   Future<Either<Failure, void>> deleteUserAccount() {
//     // TODO: implement deleteUserAccount
//     throw UnimplementedError();
//   }

//   @override
//   Future<Either<Failure, UserModel>> getUserProfile() {
//     // TODO: implement getUserProfile
//     throw UnimplementedError();
//   }

//   @override
//   Future<Either<Failure, UserModel>> updateUserProfile({
//     required String firstName,
//     required String lastName,
//     required String email,
//   }) {
//     // TODO: implement updateUserProfile
//     throw UnimplementedError();
//   }
// }
