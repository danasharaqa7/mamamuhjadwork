import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:muhjaaa/services/api_service.dart';
import 'package:muhjaaa/models/baby_info_model.dart';
import 'package:muhjaaa/repositories/child_repository.dart';

import 'package:muhjaaa/repositories/failure.dart';
import 'package:muhjaaa/utils/either.dart';

class ChildRepositoryImpl implements ChildRepository {
  final ApiService _apiService;

  ChildRepositoryImpl({required ApiService apiService})
    : _apiService = apiService;

  String _handleDioError(DioException e) {
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return 'فشل الاتصال بالخادم، يرجى التحقق من اتصالك بالإنترنت والمحاولة مرة أخرى.';
    }

    String errorMessage = 'An unexpected error occurred.';
    if (e.response?.data != null && e.response!.data is Map) {
      final responseData = e.response!.data as Map<String, dynamic>;
      if (responseData.containsKey('detail')) {
        return responseData['detail'].toString();
      }
      return responseData.entries
          .map((entry) => '${entry.key}: ${entry.value.toString()}')
          .join('\n');
    }
    return e.message ?? errorMessage;
  }

  @override
  Future<Either<Failure, void>> createChild(BabyInfoModel childInfo) async {
    try {
      await _apiService.post(
        '/accounts/children/create/',
        data: childInfo.toJson(),
      );
      return const Right(null);
    } on DioException catch (e) {
      return Left(Failure(_handleDioError(e)));
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<BabyInfoModel>>> getChildren() async {
    try {
      final response = await _apiService.get('/accounts/children/');

      if (response is Map<String, dynamic> && response.containsKey('results')) {
        final resultsList = response['results'] as List;
        final List<BabyInfoModel> children = [];
        for (final item in resultsList) {
          if (item is Map<String, dynamic>) {
            children.add(BabyInfoModel.fromJson(item));
          }
        }
        return Right(children);
      } else if (response is List) {
        final List<BabyInfoModel> children = [];
        for (final item in response) {
          if (item is Map<String, dynamic>) {
            children.add(BabyInfoModel.fromJson(item));
          }
        }
        return Right(children);
      }

      return const Left(
        Failure('Failed to parse children: Unexpected response format.'),
      );
    } on DioException catch (e) {
      return Left(Failure(_handleDioError(e)));
    } catch (e) {
      return Left(
        Failure('An error occurred while processing data: ${e.toString()}'),
      );
    }
  }

  @override
  Future<Either<Failure, BabyInfoModel>> getChildDetails(int childId) async {
    try {
      final response = await _apiService.get('/accounts/children/$childId/');
      if (response is Map<String, dynamic>) {
        return Right(BabyInfoModel.fromJson(response));
      }
      return const Left(Failure('Failed to parse child details.'));
    } on DioException catch (e) {
      return Left(Failure(_handleDioError(e)));
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, BabyInfoModel>> updateChild(
    BabyInfoModel childInfo,
  ) async {
    if (childInfo.id == null) {
      return const Left(Failure('Child ID is null, cannot update.'));
    }
    try {
      final response = await _apiService.put(
        '/accounts/children/${childInfo.id}/update/',
        data: childInfo.toJson(),
      );
      if (response is Map<String, dynamic>) {
        final updatedChild = BabyInfoModel.fromJson(response);
        return Right(updatedChild);
      }
      return const Left(Failure('Failed to parse updated child response.'));
    } on DioException catch (e) {
      return Left(Failure(_handleDioError(e)));
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteChild(int childId) async {
    try {
      await _apiService.delete('/accounts/children/$childId/delete/');
      return const Right(null);
    } on DioException catch (e) {
      return Left(Failure(_handleDioError(e)));
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }
}
