// lib/data/repositories/auth_repository_impl.dart

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:muhjaaa/services/api_service.dart';
import 'package:muhjaaa/services/local_storage_service.dart';
import 'package:muhjaaa/models/auth_response_model.dart';
import 'package:muhjaaa/models/user_model.dart';
import 'package:muhjaaa/repositories/auth_repository.dart';
import 'package:muhjaaa/repositories/failure.dart';
import 'package:muhjaaa/utils/either.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';

class AuthRepositoryImpl implements AuthRepository {
  final ApiService _apiService;
  final LocalStorageService _localStorageService;

  final GoogleSignIn _googleSignIn = GoogleSignIn(
    serverClientId:
        '563934480981-a1c67tpsaq9rog0t7nc6bmogkl6tavcu.apps.googleusercontent.com',
  );

  AuthRepositoryImpl({
    required ApiService apiService,
    required LocalStorageService localStorageService,
  })  : _apiService = apiService,
        _localStorageService = localStorageService;

  String _handleDioError(DioException e) {
    String errorMessage = 'An unexpected error occurred.';
    if (e.response?.data != null && e.response!.data is Map) {
      final responseData = e.response!.data;
      if (responseData.containsKey('detail')) {
        return responseData['detail'];
      }
      return responseData.entries.map((entry) {
        if (entry.value is List && (entry.value as List).isNotEmpty) {
          return "${entry.key}: ${(entry.value as List).first}";
        }
        return "${entry.key}: ${entry.value}";
      }).join('\n');
    } else if (e.response?.data is String) {
      return e.response!.data;
    }
    return e.message ?? errorMessage;
  }

  Future<GoogleSignInAccount?> _performGoogleSignIn() async {
    try {
      return await _googleSignIn.signIn().timeout(const Duration(seconds: 15));
    } catch (e) {
      await _googleSignIn.signOut();
      debugPrint("Google Sign-In failed or was cancelled: $e");
      return null;
    }
  }

  @override
  Future<Either<Failure, UserModel>> signInWithGoogle() async {
    final GoogleSignInAccount? googleUser = await _performGoogleSignIn();

    if (googleUser == null) {
      return const Left(
          Failure('تم إلغاء تسجيل الدخول بواسطة جوجل أو حدث خطأ.'));
    }

    try {
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;
      final String? idToken = googleAuth.idToken;

      if (idToken == null) {
        return const Left(Failure('لم نتمكن من الحصول على التوكن من جوجل.'));
      }

      final response = await _apiService.post(
        '/auth/google/',
        data: {'token': idToken},
      );

      final authResponse = AuthResponseModel.fromJson(response);
      await _localStorageService.saveTokens(
        accessToken: authResponse.accessToken,
        refreshToken: authResponse.refreshToken,
      );

      return await getUserProfile();
    } on DioException catch (e) {
      return Left(Failure(_handleDioError(e)));
    } catch (error) {
      return Left(Failure(
          'فشلت عملية تسجيل الدخول بعد الحصول على بيانات جوجل: ${error.toString()}'));
    }
  }

  @override
  Future<Either<Failure, UserModel>> checkAuthStatus() async {
    final accessToken = await _localStorageService.getAccessToken();
    if (accessToken == null) {
      return const Left(Failure('No token found'));
    }
    return await getUserProfile();
  }

  @override
  Future<Either<Failure, void>> deleteUserAccount() async {
    try {
      await _apiService.delete('/accounts/account/delete/');
      return const Right(null);
    } on DioException catch (e) {
      return Left(Failure(_handleDioError(e)));
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserModel>> getUserProfile() async {
    try {
      final userJson = await _apiService.get('/accounts/me/');
      final user = UserModel.fromJson(userJson);
      return Right(user);
    } on DioException catch (e) {
      return Left(Failure(_handleDioError(e)));
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserModel>> login(
      String username, String password) async {
    try {
      final response = await _apiService.post(
        '/auth/login/',
        data: {'username': username, 'password': password},
      );
      final authResponse = AuthResponseModel.fromJson(response);
      await _localStorageService.saveTokens(
        accessToken: authResponse.accessToken,
        refreshToken: authResponse.refreshToken,
      );
      return await getUserProfile();
    } on DioException catch (e) {
      return Left(Failure(_handleDioError(e)));
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    // ✅ --- THIS IS THE FIX ---
    // We now explicitly log the user out of OneSignal to ensure a clean state.
    if (!kIsWeb) {
      OneSignal.logout();
    }
    // Then, we proceed with the existing logout logic.
    if (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS) {
      await _googleSignIn.signOut();
    }
    await _localStorageService.clearTokens();
    return const Right(null);
  }

  @override
  Future<Either<Failure, void>> resetPassword(
      {required String email,
      required String code,
      required String newPassword}) async {
    try {
      await _apiService.post(
        '/auth/reset-password/',
        data: {'email': email, 'code': code, 'new_password': newPassword},
      );
      return const Right(null);
    } on DioException catch (e) {
      return Left(Failure(_handleDioError(e)));
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> sendPasswordResetCode(String email) async {
    try {
      await _apiService.post('/auth/send-reset-code/', data: {'email': email});
      return const Right(null);
    } on DioException catch (e) {
      return Left(Failure(_handleDioError(e)));
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserModel>> signup(
      {required String username,
      required String email,
      required String password,
      String? firstName,
      String? lastName}) async {
    try {
      await _apiService.post(
        '/auth/signup/',
        data: {
          'username': username,
          'email': email,
          'password': password,
          'first_name': firstName ?? '',
          'last_name': lastName ?? '',
          'role': 'USER',
        },
      );
      return await login(username, password);
    } on DioException catch (e) {
      return Left(Failure(_handleDioError(e)));
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updatePlayerId(String playerId) async {
    try {
      await _apiService.post(
        '/accounts/update-player-id/',
        data: {'player_id': playerId},
      );
      debugPrint(
        "✅✅✅ MISSION COMPLETE: Player ID sent successfully to the correct endpoint!",
      );
      return const Right(null);
    } on DioException catch (e) {
      debugPrint("❌ Failed to send Player ID. Error: $e");
      return Left(Failure(_handleDioError(e)));
    } catch (e) {
      debugPrint("❌ An unexpected error occurred while sending Player ID: $e");
      return Left(Failure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserModel>> updateUserProfile(
      {required String firstName,
      required String lastName,
      required String email}) async {
    try {
      final response = await _apiService.put(
        '/accounts/me/update/',
        data: {'first_name': firstName, 'last_name': lastName, 'email': email},
      );
      final updatedUser = UserModel.fromJson(response);
      return Right(updatedUser);
    } on DioException catch (e) {
      return Left(Failure(_handleDioError(e)));
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }
}
