// lib/cubits/chat_list/chat_list_state.dart

import 'package:equatable/equatable.dart';
import 'package:muhjaaa/models/chat_preview_model.dart';
import 'package:muhjaaa/models/doctor_profile_model.dart';

abstract class ChatListState extends Equatable {
  const ChatListState();
  @override
  List<Object> get props => [];
}

class ChatListInitial extends ChatListState {}

class ChatListLoading extends ChatListState {}

class ChatListLoaded extends ChatListState {
  final List<DoctorProfile> activeDoctors;
  final List<ChatPreview> chatPreviews;

  const ChatListLoaded({
    required this.activeDoctors,
    required this.chatPreviews,
  });

  @override
  List<Object> get props => [activeDoctors, chatPreviews];
}

class ChatListFailure extends ChatListState {
  final String message;
  const ChatListFailure(this.message);
  @override
  List<Object> get props => [message];
}
