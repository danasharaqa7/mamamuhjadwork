// lib/repositories/chat_repository.dart

import 'dart:async';
import 'package:muhjaaa/models/chat_preview_model.dart';
import 'package:muhjaaa/models/message_model.dart';
import 'package:muhjaaa/repositories/failure.dart';
import 'package:muhjaaa/utils/either.dart';

abstract class ChatRepository {
  Future<Either<Failure, int>> startChatSession(int doctorId);

  Future<Either<Failure, Stream<Message>>> getMessages({
    required int sessionId,
  });

  void sendMessage({required String text});

  void dispose();

  // ✅ --- NEW METHODS ADDED --- ✅
  Future<Either<Failure, List<ChatPreview>>> getChatSessions();
  Future<Either<Failure, List<int>>> getOnlineDoctorIds();
}
