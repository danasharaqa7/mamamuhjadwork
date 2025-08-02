// lib/repositories/ai_repository.dart

import 'package:muhjaaa/models/ai_chat_session_model.dart';
import 'package:muhjaaa/models/message_model.dart';
import 'package:muhjaaa/repositories/failure.dart';
import 'package:muhjaaa/utils/either.dart';

abstract class AiRepository {
  Future<Either<Failure, AiChatSession>> createSession({
    String? title,
    String? firstMessage,
  });

  Future<Either<Failure, List<AiChatSession>>> listSessions();

  Future<Either<Failure, List<Message>>> getSessionMessages(int sessionId);

  Future<Either<Failure, Message>> sendMessage({
    required int sessionId,
    required String message,
  });

  // ✅ --- ADD THIS NEW METHOD --- ✅
  Future<Either<Failure, void>> deleteSession(int sessionId);
}
