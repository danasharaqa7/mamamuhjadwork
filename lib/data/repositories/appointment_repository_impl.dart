// lib/data/repositories/appointment_repository_impl.dart
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:muhjaaa/models/my_appointment_model.dart';
import 'package:muhjaaa/repositories/appointment_repository.dart';
import 'package:muhjaaa/repositories/failure.dart';
import 'package:muhjaaa/services/api_service.dart';
import 'package:muhjaaa/utils/either.dart';

class AppointmentRepositoryImpl implements AppointmentRepository {
  final ApiService _apiService;

  AppointmentRepositoryImpl(this._apiService);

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
      } else if (responseData is String && responseData.isNotEmpty) {
        return responseData;
      }
    }
    return e.message ?? defaultMessage;
  }

  @override
  Future<Either<Failure, List<MyAppointment>>> getMyAppointments({
    required String category,
  }) async {
    try {
      final response = await _apiService.get(
        '/consultations/appointments/$category/',
      );
      final appointments = (response['results'] as List)
          .map((data) => MyAppointment.fromJson(data))
          .toList();
      return Right(appointments);
    } on DioException catch (e) {
      return Left(Failure(_handleDioError(e, 'Failed to get appointments.')));
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> createAppointment({
    required int doctorId,
    required DateTime date,
    required String time,
  }) async {
    try {
      final formattedDate = DateFormat('yyyy-MM-dd').format(date);
      // ✅ FIX: Ensure time is formatted correctly as HH:MM
      final formattedTime = time.length >= 5 ? time.substring(0, 5) : time;

      final payload = {
        'doctor': doctorId,
        'date': formattedDate,
        'time': formattedTime,
      };

      // ✅ CHECKPOINT 1: Log the payload being sent to the server.
      debugPrint("🚀 Sending booking request with payload: $payload");

      await _apiService.post(
        '/consultations/appointments/create/',
        data: payload,
      );
      return const Right(null);
    } on DioException catch (e) {
      // Also log the error if it happens here
      debugPrint(
          "❌ Booking failed at repository level: ${_handleDioError(e, 'فشل حجز الموعد')}");
      return Left(Failure(_handleDioError(e, 'فشل حجز الموعد')));
    } catch (e) {
      debugPrint("❌ Booking failed with unexpected error: ${e.toString()}");
      return Left(Failure('حدث خطأ غير متوقع: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteAppointment(String appointmentId) async {
    try {
      await _apiService.delete(
        '/consultations/appointments/$appointmentId/delete/',
      );
      return const Right(null);
    } on DioException catch (e) {
      return Left(Failure(_handleDioError(e, 'فشل حذف الموعد')));
    } catch (e) {
      return Left(Failure('حدث خطأ غير متوقع: ${e.toString()}'));
    }
  }
}
