// lib/data/repositories/chat_repository_impl.dart

import 'dart:async';
import 'package:dio/dio.dart';
import 'package:muhjaaa/models/chat_preview_model.dart';
import 'package:muhjaaa/services/api_service.dart';
import 'package:muhjaaa/services/local_storage_service.dart';
import 'package:muhjaaa/services/web_socket_manager.dart';
import 'package:muhjaaa/models/message_model.dart';
import 'package:muhjaaa/repositories/chat_repository.dart';
import 'package:muhjaaa/repositories/failure.dart';
import 'package:muhjaaa/utils/either.dart';

class ChatRepositoryImpl implements ChatRepository {
  final ApiService _apiService;
  final WebSocketManager _webSocketManager;

  ChatRepositoryImpl({
    required ApiService apiService,
    required LocalStorageService localStorageService,
  })  : _apiService = apiService,
        _webSocketManager = WebSocketManager(localStorageService);

  String _handleDioError(DioException e) {
    if (e.response?.data != null && e.response!.data is Map) {
      return e.response!.data['detail'] ?? 'An unknown error occurred';
    }
    return e.message ?? 'An unexpected network error.';
  }

  @override
  Future<Either<Failure, int>> startChatSession(int doctorId) async {
    try {
      final response = await _apiService.post(
        '/chat/start/',
        data: {'doctor_id': doctorId},
      );
      if (response is Map<String, dynamic> &&
          response.containsKey('session_id')) {
        return Right(response['session_id']);
      }
      return const Left(Failure('Failed to get session ID from server.'));
    } on DioException catch (e) {
      return Left(Failure(_handleDioError(e)));
    } catch (e) {
      return Left(Failure('An unexpected error: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Stream<Message>>> getMessages({
    required int sessionId,
  }) async {
    try {
      await _webSocketManager.connect(sessionId);
      if (_webSocketManager.messages != null) {
        return Right(_webSocketManager.messages!);
      } else {
        return const Left(Failure("WebSocket connection failed."));
      }
    } catch (e) {
      return Left(Failure("Error connecting to chat: ${e.toString()}"));
    }
  }

  @override
  void sendMessage({required String text}) {
    _webSocketManager.sendMessage(text);
  }

  @override
  void dispose() {
    _webSocketManager.disconnect();
  }

  // ✅ --- IMPLEMENTATION OF NEW METHODS --- ✅
  @override
  Future<Either<Failure, List<ChatPreview>>> getChatSessions() async {
    try {
      final response = await _apiService.get('/chat/mother/sessions/');
      final sessions =
          (response as List).map((data) => ChatPreview.fromJson(data)).toList();
      return Right(sessions);
    } on DioException catch (e) {
      return Left(Failure(_handleDioError(e)));
    } catch (e) {
      return Left(Failure('An unexpected error occurred: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<int>>> getOnlineDoctorIds() async {
    try {
      final response = await _apiService.get('/accounts/doctors/online/');
      final ids = List<int>.from(response['online_doctors'] as List);
      return Right(ids);
    } on DioException catch (e) {
      return Left(Failure(_handleDioError(e)));
    } catch (e) {
      return Left(Failure('An unexpected error occurred: ${e.toString()}'));
    }
  }
}
