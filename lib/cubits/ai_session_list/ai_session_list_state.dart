// lib/cubits/ai_session_list/ai_session_list_state.dart

part of 'ai_session_list_cubit.dart';

abstract class AiSessionListState extends Equatable {
  const AiSessionListState();

  @override
  List<Object> get props => [];
}

class AiSessionListInitial extends AiSessionListState {}

class AiSessionListLoading extends AiSessionListState {}

class AiSessionListLoaded extends AiSessionListState {
  final List<AiChatSession> sessions;

  const AiSessionListLoaded(this.sessions);

  @override
  List<Object> get props => [sessions];
}

class AiSessionListFailure extends AiSessionListState {
  final String message;

  const AiSessionListFailure(this.message);

  @override
  List<Object> get props => [message];
}
