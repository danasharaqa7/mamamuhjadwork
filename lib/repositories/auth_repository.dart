import 'package:muhjaaa/models/user_model.dart';
import 'package:muhjaaa/repositories/failure.dart';
import 'package:muhjaaa/utils/either.dart';

abstract class AuthRepository {
  Future<Either<Failure, UserModel>> checkAuthStatus();
  Future<Either<Failure, UserModel>> login(String username, String password);
  Future<Either<Failure, UserModel>> signup({
    required String username,
    required String email,
    required String password,
    String? firstName,
    String? lastName,
  });
  Future<Either<Failure, UserModel>> signInWithGoogle();
  Future<Either<Failure, void>> logout();
  Future<Either<Failure, void>> sendPasswordResetCode(String email);
  Future<Either<Failure, void>> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  });
  Future<Either<Failure, UserModel>> getUserProfile();
  Future<Either<Failure, UserModel>> updateUserProfile({
    required String firstName,
    required String lastName,
    required String email,
  });
  Future<Either<Failure, void>> deleteUserAccount();

  // ✅ --- أضف هذه الدالة الجديدة --- ✅
  Future<Either<Failure, void>> updatePlayerId(String playerId);
}
