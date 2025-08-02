// lib/cubits/ai_chat/ai_chat_cubit.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:muhjaaa/cubits/auth/auth_cubit.dart';
import 'package:muhjaaa/models/ai_chat_session_model.dart';
import 'package:muhjaaa/models/message_model.dart';
import 'package:muhjaaa/repositories/ai_repository.dart';
import 'package:muhjaaa/repositories/failure.dart';

part 'ai_chat_state.dart';

class AiChatCubit extends Cubit<AiChatState> {
  final AiRepository _aiRepository;
  final AuthCubit _authCubit;

  AiChatCubit({
    required AiRepository aiRepository,
    required AuthCubit authCubit,
  }) : _aiRepository = aiRepository,
       _authCubit = authCubit,
       super(const AiChatState());

  void initializeSession(AiChatSession session) {
    emit(state.copyWith(sessionId: session.id, sessionTitle: session.title));
    loadChatHistory(session.id);
  }

  Future<void> loadChatHistory(int sessionId) async {
    emit(state.copyWith(status: AiChatStatus.loading, sessionId: sessionId));

    final authState = _authCubit.state;
    if (authState is! Authenticated) {
      emit(
        state.copyWith(
          status: AiChatStatus.failure,
          error: 'User not authenticated',
        ),
      );
      return;
    }
    final currentUsername = authState.user.username;

    final result = await _aiRepository.getSessionMessages(sessionId);
    if (isClosed) return;

    result.fold(
      (failure) => emit(
        state.copyWith(status: AiChatStatus.failure, error: failure.message),
      ),
      (messages) {
        final correctedMessages = messages.map((msg) {
          if (msg.senderUsername == 'user') {
            return Message(
              senderUsername: currentUsername,
              message: msg.message,
              timestamp: msg.timestamp,
              isRead: msg.isRead,
            );
          }
          return msg;
        }).toList();

        emit(
          state.copyWith(
            status: AiChatStatus.success,
            messages: correctedMessages,
          ),
        );
      },
    );
  }

  // =======================================================================
  // ✅ --- الحل النهائي والحقيقي المبني مباشرة على وثائق الـ API --- ✅
  // =======================================================================
  Future<void> sendMessage(String text, {required String userUsername}) async {
    // 1. عرض رسالة المستخدم في الواجهة فورًا (تحديث وهمي).
    final userMessage = Message(
      senderUsername: userUsername,
      message: text,
      timestamp: DateTime.now().toIso8601String(),
    );
    final optimisticMessages = List<Message>.from(state.messages)
      ..add(userMessage);
    emit(
      state.copyWith(
        messages: optimisticMessages,
        status: AiChatStatus.loading,
      ),
    );

    try {
      int sessionId;

      // 2. التحقق إذا كانت المحادثة جديدة.
      if (state.sessionId == null) {
        // --- الخطوة الأولى في المحادثة الجديدة: إنشاء الجلسة ---
        // نمرر `first_message` كما هو مطلوب في الوثائق.
        final sessionResult = await _aiRepository.createSession(
          firstMessage: text,
        );

        if (isClosed) return;

        // نستخرج الـ ID من النتيجة.
        sessionId = sessionResult.fold(
          (failure) => throw failure, // إذا فشل، أوقف العملية وألقِ خطأً.
          (newSession) {
            // عند النجاح، حدّث حالة الـ Cubit بالمعلومات الجديدة.
            emit(
              state.copyWith(
                sessionId: newSession.id,
                sessionTitle: newSession.title,
              ),
            );
            return newSession.id;
          },
        );
      } else {
        // إذا كانت المحادثة موجودة، نستخدم الـ ID الحالي.
        sessionId = state.sessionId!;
      }

      // --- الخطوة الثانية: إرسال الرسالة للحصول على الرد ---
      // هذه الخطوة تُنفذ دائمًا، سواء كانت المحادثة جديدة أو قديمة.
      final messageResult = await _aiRepository.sendMessage(
        sessionId: sessionId,
        message: text,
      );

      if (isClosed) return;

      messageResult.fold(
        (failure) {
          throw failure;
        },
        (aiMessage) {
          // عند النجاح، نضيف رد الذكاء الاصطناعي إلى القائمة.
          final finalMessages = List<Message>.from(state.messages)
            ..add(aiMessage);
          emit(
            state.copyWith(
              status: AiChatStatus.success,
              messages: finalMessages,
            ),
          );
        },
      );
    } catch (e) {
      // مكان واحد للتعامل مع كل الأخطاء (من إنشاء الجلسة أو إرسال الرسالة).
      final originalMessages = List<Message>.from(state.messages)
        ..remove(userMessage);
      final errorMessage = e is Failure ? e.message : e.toString();
      if (isClosed) return;
      emit(
        state.copyWith(
          messages: originalMessages,
          status: AiChatStatus.failure,
          error: errorMessage,
        ),
      );
    }
  }
}
