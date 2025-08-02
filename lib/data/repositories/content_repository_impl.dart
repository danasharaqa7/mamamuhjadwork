import 'package:dio/dio.dart';
import 'package:muhjaaa/models/content_models.dart';
import 'package:muhjaaa/repositories/content_repository.dart';
import 'package:muhjaaa/repositories/failure.dart';
import 'package:muhjaaa/services/api_service.dart';
import 'package:muhjaaa/utils/either.dart';

class ContentRepositoryImpl implements ContentRepository {
  final ApiService _apiService;

  ContentRepositoryImpl({required ApiService apiService})
      : _apiService = apiService;

  String _handleDioError(DioException e, String defaultMessage) {
    if (e.response?.data != null) {
      final responseData = e.response!.data;
      if (responseData is Map<String, dynamic>) {
        if (responseData.containsKey('detail')) {
          return responseData['detail'].toString();
        }
        return responseData.values.map((e) => e.toString()).join(', ');
      } else if (responseData is List && responseData.isNotEmpty) {
        return responseData[0].toString();
      } else if (responseData is String) {
        return responseData;
      }
    }
    return e.message ?? defaultMessage;
  }

  @override
  Future<Either<Failure, List<ArticleContent>>> getArticles() async {
    try {
      final response = await _apiService.get('/library/articles/');
      if (response is Map<String, dynamic> && response.containsKey('results')) {
        final resultsList = response['results'] as List;
        final articles =
            resultsList.map((json) => ArticleContent.fromJson(json)).toList();
        return Right(articles);
      } else {
        return const Left(Failure('صيغة استجابة المقالات غير صحيحة.'));
      }
    } on DioException catch (e) {
      return Left(Failure(_handleDioError(e, 'فشل جلب المقالات')));
    } catch (e) {
      return Left(Failure('حدث خطأ غير متوقع: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<CardContent>>> getCards() async {
    try {
      final response = await _apiService.get('/library/cards/');
      if (response is Map<String, dynamic> && response.containsKey('results')) {
        final resultsList = response['results'] as List;
        final cards =
            resultsList.map((json) => CardContent.fromJson(json)).toList();
        return Right(cards);
      } else {
        return const Left(Failure('صيغة استجابة البطاقات غير صحيحة.'));
      }
    } on DioException catch (e) {
      return Left(Failure(_handleDioError(e, 'فشل جلب البطاقات')));
    } catch (e) {
      return Left(Failure('حدث خطأ غير متوقع: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, CardContent>> getCardDetails(String cardId) async {
    try {
      final response = await _apiService.get('/library/cards/$cardId/');
      final card = CardContent.fromJson(response);
      return Right(card);
    } on DioException catch (e) {
      return Left(Failure(_handleDioError(e, 'فشل جلب تفاصيل البطاقة')));
    } catch (e) {
      return Left(Failure('حدث خطأ غير متوقع: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<VideoContent>>> getVideos() async {
    try {
      final response = await _apiService.get('/library/videos/');

      List<dynamic>? videoList;
      if (response is Map<String, dynamic> && response.containsKey('results')) {
        videoList = response['results'] as List?;
      } else if (response is List) {
        videoList = response;
      }

      if (videoList != null) {
        final videos =
            videoList.map((data) => VideoContent.fromJson(data)).toList();
        return Right(videos);
      }

      return const Left(Failure('Failed to parse videos.'));
    } on DioException catch (e) {
      return Left(Failure(_handleDioError(e, 'Failed to fetch videos.')));
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, ArticleContent>> getArticleDetails(
    String articleId,
  ) async {
    try {
      // هذا الاستدعاء يظل كما هو لأنه يجلب مقالاً واحداً كاملاً
      final response = await _apiService.get('/library/articles/$articleId/');
      final article = ArticleContent.fromJson(response);
      return Right(article);
    } on DioException catch (e) {
      return Left(Failure(_handleDioError(e, 'فشل جلب تفاصيل المقال')));
    } catch (e) {
      return Left(Failure('حدث خطأ غير متوقع: ${e.toString()}'));
    }
  }
}
