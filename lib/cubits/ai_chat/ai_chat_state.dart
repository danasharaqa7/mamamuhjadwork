// lib/cubits/ai_chat/ai_chat_state.dart

part of 'ai_chat_cubit.dart';

enum AiChatStatus { initial, loading, success, failure }

class AiChatState extends Equatable {
  // ✅ --- تم إضافة هذين الحقلين --- ✅
  final int? sessionId;
  final String? sessionTitle;

  final List<Message> messages;
  final AiChatStatus status;
  final String? error;

  const AiChatState({
    this.sessionId,
    this.sessionTitle,
    this.messages = const [],
    this.status = AiChatStatus.initial,
    this.error,
  });

  AiChatState copyWith({
    int? sessionId,
    String? sessionTitle,
    List<Message>? messages,
    AiChatStatus? status,
    String? error,
    bool clearError = false, // Helper to clear error message
  }) {
    return AiChatState(
      sessionId: sessionId ?? this.sessionId,
      sessionTitle: sessionTitle ?? this.sessionTitle,
      messages: messages ?? this.messages,
      status: status ?? this.status,
      error: clearError ? null : error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [sessionId, sessionTitle, messages, status, error];
}
