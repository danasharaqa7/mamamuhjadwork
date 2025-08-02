// lib/cubits/experience/experience_cubit.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:muhjaaa/cubits/experience/experience_state.dart';
import 'package:muhjaaa/repositories/experience_repository.dart';

class ExperienceCubit extends Cubit<ExperienceState> {
  final ExperienceRepository _experienceRepository;

  ExperienceCubit(this._experienceRepository) : super(const ExperienceState());

  // ✅ FETCHES ONLY THE PUBLIC, APPROVED POSTS
  Future<void> fetchApprovedPosts() async {
    // Only show loading if the list is currently empty
    if (state.approvedPosts.isEmpty) {
      emit(state.copyWith(status: ExperienceStatus.loading));
    }

    final result = await _experienceRepository.getApprovedPosts();
    if (isClosed) return;
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: ExperienceStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (posts) => emit(state.copyWith(
        status: ExperienceStatus.success,
        approvedPosts: posts,
      )),
    );
  }

  // ✅ FETCHES ONLY THE USER'S PERSONAL POSTS
  Future<void> fetchMyPosts() async {
    if (state.myPosts.isEmpty) {
      emit(state.copyWith(status: ExperienceStatus.loading));
    }
    final result = await _experienceRepository.getMyPosts();
    if (isClosed) return;
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: ExperienceStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (posts) => emit(
        state.copyWith(status: ExperienceStatus.success, myPosts: posts),
      ),
    );
  }

  // The submit logic remains the same, but now returns the result
  Future<bool> submitPost({
    required String title,
    required String content,
  }) async {
    emit(state.copyWith(status: ExperienceStatus.submitting));
    final result = await _experienceRepository.submitPost(
      title: title,
      content: content,
    );
    if (isClosed) return false;

    return result.fold(
      (failure) {
        emit(
          state.copyWith(
            status: ExperienceStatus.failure,
            errorMessage: failure.message,
          ),
        );
        return false;
      },
      (_) {
        // After submitting, refresh both lists to ensure consistency
        fetchMyPosts();
        emit(state.copyWith(status: ExperienceStatus.success));
        return true;
      },
    );
  }
}
