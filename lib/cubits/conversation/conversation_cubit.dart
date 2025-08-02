// lib/cubits/conversation/conversation_cubit.dart

import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:muhjaaa/cubits/auth/auth_cubit.dart';
import 'package:muhjaaa/models/message_model.dart';
import 'package:muhjaaa/repositories/chat_repository.dart';
import 'package:muhjaaa/repositories/failure.dart';

part 'conversation_state.dart';

class ConversationCubit extends Cubit<ConversationState> {
  final ChatRepository _repository;
  final AuthCubit _authCubit;

  // ✅ --- THE FIX IS HERE --- ✅
  // Both are now nullable, as one of them will be provided.
  final int? sessionId;
  final int? doctorId;

  StreamSubscription<Message>? _messagesSubscription;
  Timer? _sessionTimer;

  ConversationCubit({
    required ChatRepository repository,
    required AuthCubit authCubit,
    this.sessionId,
    this.doctorId,
  })  : _repository = repository,
        _authCubit = authCubit,
        super(const ConversationState());

  Future<void> initiateChat() async {
    emit(state.copyWith(status: ConversationStatus.loading));

    // ✅ --- INTELLIGENT LOGIC --- ✅
    // If we already have a session ID, we listen to it directly.
    if (sessionId != null) {
      await _listenToMessages(sessionId!);
    }
    // Otherwise, if we have a doctor ID, we must create a new session first.
    else if (doctorId != null) {
      final sessionResult = await _repository.startChatSession(doctorId!);
      if (isClosed) return;
      sessionResult.fold(
        (failure) {
          emit(state.copyWith(
              status: ConversationStatus.failure, error: failure.message));
        },
        (newSessionId) async {
          // Once the new session is created, we listen to it.
          await _listenToMessages(newSessionId);
        },
      );
    }
    // If neither ID is provided, it's an error.
    else {
      emit(state.copyWith(
          status: ConversationStatus.failure,
          error: 'No Session ID or Doctor ID was provided.'));
    }
  }

  // This is the single, reusable method for listening to a WebSocket.
  Future<void> _listenToMessages(int currentSessionId) async {
    final messagesStreamResult = await _repository.getMessages(
      sessionId: currentSessionId,
    );

    if (isClosed) return;

    messagesStreamResult.fold(
      (failure) {
        emit(state.copyWith(
            status: ConversationStatus.failure, error: failure.message));
      },
      (messageStream) {
        _messagesSubscription?.cancel();
        _messagesSubscription = messageStream.listen(
          (message) => _onMessageReceived(message),
          onError: (error) => emit(state.copyWith(
              status: ConversationStatus.failure, error: error.toString())),
        );
        emit(state.copyWith(status: ConversationStatus.success));
      },
    );
  }

  // The rest of the file remains the same...
  void _onMessageReceived(Message message) {
    if (isClosed) return;
    final authState = _authCubit.state;
    if (authState is! Authenticated) return;
    final currentUser = authState.user;
    final isDoctorMessage = message.senderUsername != currentUser.username;
    if (isDoctorMessage &&
        state.sessionTimer == null &&
        _sessionTimer == null) {
      _startSessionTimer();
    }
    final updatedMessages = List<Message>.from(state.messages)..add(message);
    emit(state.copyWith(
        messages: updatedMessages, status: ConversationStatus.success));
  }

  void _startSessionTimer() {
    debugPrint("Session timer started!");
    const sessionDuration = Duration(minutes: 15);
    emit(state.copyWith(sessionTimer: sessionDuration));
    _sessionTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (isClosed) {
        timer.cancel();
        return;
      }
      if (state.sessionTimer == null || state.sessionTimer!.inSeconds <= 0) {
        timer.cancel();
        emit(state.copyWith(sessionTimer: Duration.zero, isTimeUp: true));
        return;
      }
      final newTime = state.sessionTimer! - const Duration(seconds: 1);
      emit(state.copyWith(sessionTimer: newTime));
    });
  }

  void sendMessage(String text) {
    _repository.sendMessage(text: text);
  }

  @override
  Future<void> close() {
    _messagesSubscription?.cancel();
    _sessionTimer?.cancel();
    _repository.dispose();
    return super.close();
  }
}
