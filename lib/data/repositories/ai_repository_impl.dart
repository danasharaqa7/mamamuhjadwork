// lib/data/repositories/ai_repository_impl.dart

import 'package:dio/dio.dart';
import 'package:muhjaaa/models/ai_chat_session_model.dart';
import 'package:muhjaaa/models/message_model.dart';
import 'package:muhjaaa/repositories/ai_repository.dart';
import 'package:muhjaaa/repositories/failure.dart';
import 'package:muhjaaa/services/api_service.dart';
import 'package:muhjaaa/utils/either.dart';

class AiRepositoryImpl implements AiRepository {
  final ApiService _apiService;

  AiRepositoryImpl({required ApiService apiService}) : _apiService = apiService;

  String _handleDioError(DioException e) {
    if (e.response?.data != null && e.response!.data is Map) {
      final responseData = e.response!.data;
      if (responseData.containsKey('detail')) {
        return responseData['detail'].toString();
      }
      return responseData.values.map((e) => e.toString()).join(', ');
    }
    return e.message ?? 'An unexpected error occurred.';
  }

  // ... (createSession, listSessions, getSessionMessages, sendMessage methods remain the same) ...
  @override
  Future<Either<Failure, AiChatSession>> createSession({
    String? title,
    String? firstMessage,
  }) async {
    try {
      final payload = <String, dynamic>{};
      if (title != null) {
        payload['title'] = title;
      }
      if (firstMessage != null) {
        payload['first_message'] = firstMessage;
      }

      final response = await _apiService.post(
        '/ai/sessions/create/',
        data: payload,
      );
      final session = AiChatSession.fromJson(response);
      return Right(session);
    } on DioException catch (e) {
      return Left(Failure(_handleDioError(e)));
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<AiChatSession>>> listSessions() async {
    try {
      final response = await _apiService.get('/ai/sessions/');

      if (response is Map<String, dynamic> && response.containsKey('results')) {
        final resultsList = response['results'] as List;
        final sessions = resultsList
            .map((data) => AiChatSession.fromJson(data))
            .toList();
        return Right(sessions);
      } else if (response is List) {
        final sessions = response
            .map((data) => AiChatSession.fromJson(data))
            .toList();
        return Right(sessions);
      } else {
        return const Left(
          Failure('Failed to parse sessions: Unexpected response format.'),
        );
      }
    } on DioException catch (e) {
      return Left(Failure(_handleDioError(e)));
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Message>>> getSessionMessages(
    int sessionId,
  ) async {
    try {
      final response = await _apiService.get(
        '/ai/sessions/$sessionId/messages/',
      );

      if (response is Map<String, dynamic> && response.containsKey('results')) {
        final resultsList = response['results'] as List;
        final messages = resultsList
            .map((data) => Message.fromJson(data))
            .toList();
        return Right(messages);
      } else if (response is List) {
        final messages = response
            .map((data) => Message.fromJson(data))
            .toList();
        return Right(messages);
      } else {
        return const Left(
          Failure('Failed to parse messages: Unexpected response format.'),
        );
      }
    } on DioException catch (e) {
      return Left(Failure(_handleDioError(e)));
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Message>> sendMessage({
    required int sessionId,
    required String message,
  }) async {
    try {
      final response = await _apiService.post(
        '/ai/chat/send/',
        data: {'session_id': sessionId, 'message': message},
      );
      final aiReply = Message(
        senderUsername: 'ai_mama',
        message: response['reply'] as String,
        timestamp: DateTime.now().toIso8601String(),
      );
      return Right(aiReply);
    } on DioException catch (e) {
      return Left(Failure(_handleDioError(e)));
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }

  // ✅ --- ADD THIS ENTIRE METHOD --- ✅
  @override
  Future<Either<Failure, void>> deleteSession(int sessionId) async {
    try {
      await _apiService.delete('/ai/sessions/$sessionId/delete/');
      return const Right(null);
    } on DioException catch (e) {
      return Left(Failure(_handleDioError(e)));
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }
}
