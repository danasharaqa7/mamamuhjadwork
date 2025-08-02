// lib/cubits/ai_session_list/ai_session_list_cubit.dart

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:muhjaaa/models/ai_chat_session_model.dart';
import 'package:muhjaaa/repositories/ai_repository.dart';

part 'ai_session_list_state.dart';

class AiSessionListCubit extends Cubit<AiSessionListState> {
  final AiRepository _aiRepository;

  AiSessionListCubit({required AiRepository aiRepository})
    : _aiRepository = aiRepository,
      super(AiSessionListInitial());

  Future<void> fetchSessions() async {
    emit(AiSessionListLoading());
    final result = await _aiRepository.listSessions();
    if (isClosed) return;
    result.fold(
      (failure) => emit(AiSessionListFailure(failure.message)),
      (sessions) => emit(AiSessionListLoaded(sessions)),
    );
  }

  // ✅ --- ADD THIS ENTIRE METHOD --- ✅
  Future<void> deleteSession(int sessionId) async {
    if (state is! AiSessionListLoaded) return;

    final currentState = state as AiSessionListLoaded;
    final originalSessions = List<AiChatSession>.from(currentState.sessions);

    // Optimistic UI Update: Remove the session from the list immediately.
    final updatedSessions = originalSessions
        .where((s) => s.id != sessionId)
        .toList();
    emit(AiSessionListLoaded(updatedSessions));

    // Call the repository to delete from the server.
    final result = await _aiRepository.deleteSession(sessionId);

    // If the API call fails, revert the state to show the session again.
    if (isClosed) return;
    result.fold(
      (failure) {
        emit(
          AiSessionListFailure("Failed to delete: ${failure.message}"),
        ); // Show error
        emit(AiSessionListLoaded(originalSessions)); // Revert list
      },
      (_) {
        // On success, do nothing. The UI is already updated.
      },
    );
  }
}
