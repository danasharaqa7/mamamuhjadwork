// lib/services/api_service.dart

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart'; // ✅ IMPORT for debugPrint
import 'package:muhjaaa/services/local_storage_service.dart';

class ApiService {
  final Dio _dio;
  final LocalStorageService _localStorageService;

  static const String _baseUrl = 'http://144.91.95.252:8000';

  static String getBaseUrl() => _baseUrl;

  ApiService(this._localStorageService)
      : _dio = Dio(
          BaseOptions(
            baseUrl: _baseUrl,
            headers: {
              'Content-Type': 'application/json',
            },
            connectTimeout: const Duration(seconds: 30),
            receiveTimeout: const Duration(seconds: 30),
          ),
        ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          if (options.extra['auth_required'] == false) {
            return handler.next(options);
          }

          final token = await _localStorageService.getAccessToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (DioException e, handler) async {
          if (e.response?.statusCode == 401) {
            if (e.requestOptions.path != '/auth/login/') {
              final newAccessToken = await _refreshToken();
              if (newAccessToken != null) {
                e.requestOptions.headers['Authorization'] =
                    'Bearer $newAccessToken';
                try {
                  final response = await _dio.fetch(e.requestOptions);
                  return handler.resolve(response);
                } on DioException catch (retryError) {
                  return handler.next(retryError);
                }
              }
            }
          }
          return handler.next(e);
        },
      ),
    );
  }

  Future<String?> _refreshToken() async {
    try {
      final refreshToken = await _localStorageService.getRefreshToken();
      if (refreshToken == null) return null;
      final response = await _dio.post(
        '/auth/token/refresh/',
        data: {'refresh': refreshToken},
      );
      if (response.statusCode == 200) {
        final newAccessToken = response.data['access'];
        await _localStorageService.saveAccessToken(newAccessToken);
        return newAccessToken;
      }
      return null;
    } catch (e) {
      await _localStorageService.clearTokens();
      return null;
    }
  }

  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    bool authRequired = true,
  }) async {
    // ✅ --- ADDED LOGGING ---
    debugPrint("🚀 [API GET] Requesting: $path");
    try {
      final response = await _dio.get(
        path,
        queryParameters: queryParameters,
        options: Options(extra: {'auth_required': authRequired}),
      );
      debugPrint(
          "✅ [API GET] Success ${response.statusCode}: $path\n📦 Response Body: ${response.data}");
      return response.data;
    } on DioException catch (e) {
      debugPrint("❌ [API GET] Error on $path: ${e.message}");
      debugPrint("📦 Error Response: ${e.response?.data}");
      rethrow; // Re-throw the exception so the repository can handle it
    }
  }

  Future<dynamic> post(
    String path, {
    dynamic data,
    bool authRequired = true,
  }) async {
    // ✅ --- ADDED LOGGING ---
    debugPrint("🚀 [API POST] Requesting: $path\n📦 Request Body: $data");
    try {
      final response = await _dio.post(
        path,
        data: data,
        options: Options(extra: {'auth_required': authRequired}),
      );
      debugPrint(
          "✅ [API POST] Success ${response.statusCode}: $path\n📦 Response Body: ${response.data}");
      return response.data;
    } on DioException catch (e) {
      debugPrint("❌ [API POST] Error on $path: ${e.message}");
      debugPrint("📦 Error Response: ${e.response?.data}");
      rethrow;
    }
  }

  Future<dynamic> delete(String path, {bool authRequired = true}) async {
    final response = await _dio.delete(
      path,
      options: Options(extra: {'auth_required': authRequired}),
    );
    return response.data;
  }

  Future<dynamic> put(
    String path, {
    dynamic data,
    bool authRequired = true,
  }) async {
    final response = await _dio.put(
      path,
      data: data,
      options: Options(extra: {'auth_required': authRequired}),
    );
    return response.data;
  }
}
