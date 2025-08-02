part of 'conversation_cubit.dart';

enum ConversationStatus { initial, loading, success, failure }

class ConversationState extends Equatable {
  final ConversationStatus status;
  final List<Message> messages;
  final Duration? sessionTimer;
  final bool isTimeUp;
  final String? error;

  const ConversationState({
    this.status = ConversationStatus.initial,
    this.messages = const [],
    this.sessionTimer,
    this.isTimeUp = false,
    this.error,
  });

  ConversationState copyWith({
    ConversationStatus? status,
    List<Message>? messages,
    Duration? sessionTimer,
    bool? isTimeUp,
    String? error,
  }) {
    return ConversationState(
      status: status ?? this.status,
      messages: messages ?? this.messages,
      sessionTimer: sessionTimer ?? this.sessionTimer,
      isTimeUp: isTimeUp ?? this.isTimeUp,
      error: error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [status, messages, sessionTimer, isTimeUp, error];
}
