import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:muhjaaa/models/doctor_profile_model.dart';
import 'package:muhjaaa/services/api_service.dart';
import 'package:muhjaaa/repositories/doctor_repository.dart';
import 'package:muhjaaa/repositories/failure.dart';
import 'package:muhjaaa/utils/either.dart';

class DoctorRepositoryImpl implements DoctorRepository {
  final ApiService _apiService;

  DoctorRepositoryImpl({required ApiService apiService})
      : _apiService = apiService;

  String _handleDioError(DioException e, String defaultMessage) {
    if (e.response != null) {
      if (e.response!.statusCode == 404) {
        return 'The requested resource was not found (Error 404)';
      }
      final responseData = e.response!.data;
      if (responseData is Map<String, dynamic>) {
        if (responseData.containsKey('detail')) {
          return responseData['detail'].toString();
        }
        return responseData.values.map((e) => e.toString()).join(', ');
      } else if (responseData is List && responseData.isNotEmpty) {
        return responseData[0].toString();
      } else if (responseData is String &&
          !responseData.contains('<!DOCTYPE html>')) {
        return responseData;
      }
    }
    return e.message ?? defaultMessage;
  }

  @override
  Future<Either<Failure, List<DoctorProfile>>> getDoctors({
    required String category,
  }) async {
    try {
      final response = await _apiService.get(
        '/consultations/doctors/$category/',
      );

      List<dynamic> doctorsJsonList;
      if (response is Map<String, dynamic> && response.containsKey('results')) {
        doctorsJsonList = response['results'] as List;
      } else if (response is List) {
        doctorsJsonList = response;
      } else {
        return const Left(Failure('Unknown response format for doctors list.'));
      }

      final doctors =
          doctorsJsonList.map((json) => DoctorProfile.fromJson(json)).toList();
      return Right(doctors);
    } on DioException catch (e) {
      return Left(Failure(_handleDioError(e, 'Failed to fetch doctors')));
    } catch (e) {
      return Left(Failure('An unexpected error occurred: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> rateDoctor({
    required String doctorId,
    required double rating,
    required String comment,
  }) async {
    try {
      await _apiService.post(
        '/accounts/doctors/rate/',
        data: {
          'doctor': int.parse(doctorId),
          'rating': rating,
          'comment': comment,
        },
      );
      return const Right(null);
    } on DioException catch (e) {
      return Left(Failure(_handleDioError(e, 'Failed to send rating')));
    } catch (e) {
      return Left(Failure('An unexpected error occurred: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, DoctorProfile>> getDoctorProfile(
    String doctorId,
  ) async {
    try {
      final profileJson = await _apiService.get(
        '/consultations/doctors/$doctorId/',
        authRequired: true,
      );

      if (profileJson is! Map<String, dynamic>) {
        return const Left(
          Failure("Profile API did not return a valid object."),
        );
      }

      final profile = DoctorProfile.fromJson(profileJson);
      final followedIdsResult = await getFollowedDoctorIds();
      return followedIdsResult.fold(
        (failure) {
          return Right(profile);
        },
        (followedIds) {
          final bool isTrulyFollowed = followedIds.contains(
            int.tryParse(profile.id),
          );
          return Right(profile.copyWith(isFollowed: isTrulyFollowed));
        },
      );
    } on DioException catch (e) {
      return Left(
        Failure(_handleDioError(e, 'Failed to fetch doctor profile')),
      );
    } catch (e) {
      return Left(Failure('An unexpected error occurred: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<int>>> getFollowedDoctorIds() async {
    try {
      final response = await _apiService.get('/consultations/followed/');

      if (response is Map<String, dynamic> && response.containsKey('results')) {
        final resultsList = response['results'] as List;
        final ids = resultsList
            .map((item) {
              if (item is Map<String, dynamic> && item.containsKey('doctor')) {
                return item['doctor'] as int;
              }
              return -1;
            })
            .where((id) => id != -1)
            .toList();

        return Right(ids);
      } else {
        return const Left(
          Failure('Incorrect format for followed doctors list.'),
        );
      }
    } on DioException catch (e) {
      return Left(
        Failure(_handleDioError(e, 'Failed to fetch followed doctors')),
      );
    } catch (e) {
      return Left(Failure('An unexpected error occurred: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> followDoctor(String doctorId) async {
    try {
      await _apiService.post(
        '/consultations/follow/',
        data: {'doctor': int.parse(doctorId)},
      );
      return const Right(null);
    } on DioException catch (e) {
      return Left(Failure(_handleDioError(e, 'Failed to follow doctor')));
    } catch (e) {
      return Left(Failure('An unexpected error occurred: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> unfollowDoctor(String doctorId) async {
    try {
      await _apiService.delete('/consultations/unfollow/$doctorId/');
      return const Right(null);
    } on DioException catch (e) {
      return Left(Failure(_handleDioError(e, 'Failed to unfollow doctor')));
    } catch (e) {
      return Left(Failure('An unexpected error occurred: ${e.toString()}'));
    }
  }
}
