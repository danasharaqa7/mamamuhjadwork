import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart'; // ✅ IMPORT for debugPrint
import 'package:muhjaaa/services/api_service.dart';
import 'package:muhjaaa/models/experience_post_model.dart';
import 'package:muhjaaa/repositories/experience_repository.dart';
import 'package:muhjaaa/repositories/failure.dart';
import 'package:muhjaaa/utils/either.dart';

class ExperienceRepositoryImpl implements ExperienceRepository {
  final ApiService _apiService;

  ExperienceRepositoryImpl({required ApiService apiService})
      : _apiService = apiService;

  String _handleDioError(DioException e) {
    if (e.response?.data != null && e.response!.data is Map) {
      return e.response!.data['detail'] ?? 'An unknown error occurred.';
    }
    return e.message ?? 'An unexpected network error.';
  }

  @override
  Future<Either<Failure, List<ExperiencePostModel>>> getApprovedPosts() async {
    // ✅ --- ADDED LOGGING ---
    debugPrint(
        "📖 [Experiences] Fetching ALL approved posts for mothers' screen...");
    try {
      final response = await _apiService.get('/experience/approved/');

      List<dynamic>? postsList;
      if (response is Map<String, dynamic> && response.containsKey('results')) {
        postsList = response['results'] as List?;
      } else if (response is List) {
        postsList = response;
      }

      if (postsList != null) {
        final posts = postsList
            .map((data) => ExperiencePostModel.fromJson(data))
            .toList();
        debugPrint(
            "✅ [Experiences] Successfully parsed ${posts.length} approved posts.");
        return Right(posts);
      }

      debugPrint("❌ [Experiences] Failed to parse approved posts.");
      return const Left(Failure('Failed to parse experience posts.'));
    } on DioException catch (e) {
      return Left(Failure(_handleDioError(e)));
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<ExperiencePostModel>>> getMyPosts() async {
    // ✅ --- ADDED LOGGING ---
    debugPrint(
        "👤 [Experiences] Fetching CURRENT USER'S posts for 'My Experiences' screen...");
    try {
      final response = await _apiService.get('/experience/me/');

      List<dynamic>? postsList;
      if (response is Map<String, dynamic> && response.containsKey('results')) {
        postsList = response['results'] as List?;
      } else if (response is List) {
        postsList = response;
      }

      if (postsList != null) {
        final posts = postsList
            .map((data) => ExperiencePostModel.fromJson(data))
            .toList();
        debugPrint(
            "✅ [Experiences] Successfully parsed ${posts.length} of the user's own posts.");
        return Right(posts);
      }

      debugPrint("❌ [Experiences] Failed to parse user's posts.");
      return const Left(Failure('Failed to parse your experience posts.'));
    } on DioException catch (e) {
      return Left(Failure(_handleDioError(e)));
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> submitPost({
    required String title,
    required String content,
  }) async {
    // ✅ --- ADDED LOGGING ---
    debugPrint("📤 [Experiences] Submitting a NEW post...");
    try {
      await _apiService.post(
        '/experience/create/',
        data: {'title': title, 'content': content},
      );
      debugPrint("✅ [Experiences] Successfully submitted new post.");
      return const Right(null);
    } on DioException catch (e) {
      return Left(Failure(_handleDioError(e)));
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }
}
