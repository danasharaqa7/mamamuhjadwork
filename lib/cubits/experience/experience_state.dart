// lib/cubits/experience/experience_state.dart

import 'package:equatable/equatable.dart';
import 'package:muhjaaa/models/experience_post_model.dart';

enum ExperienceStatus { initial, loading, success, failure, submitting }

class ExperienceState extends Equatable {
  final ExperienceStatus status;
  // ✅ HOLDS ALL APPROVED POSTS FOR THE PUBLIC SCREEN
  final List<ExperiencePostModel> approvedPosts;
  // ✅ HOLDS THE USER'S OWN POSTS FOR THEIR SCREEN
  final List<ExperiencePostModel> myPosts;
  final String? errorMessage;

  const ExperienceState({
    this.status = ExperienceStatus.initial,
    this.approvedPosts = const [],
    this.myPosts = const [],
    this.errorMessage,
  });

  ExperienceState copyWith({
    ExperienceStatus? status,
    List<ExperiencePostModel>? approvedPosts,
    List<ExperiencePostModel>? myPosts,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ExperienceState(
      status: status ?? this.status,
      approvedPosts: approvedPosts ?? this.approvedPosts,
      myPosts: myPosts ?? this.myPosts,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, approvedPosts, myPosts, errorMessage];
}
