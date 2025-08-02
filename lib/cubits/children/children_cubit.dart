import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:muhjaaa/models/baby_info_model.dart';
import 'package:muhjaaa/repositories/child_repository.dart';

part 'children_state.dart';

class ChildrenCubit extends Cubit<ChildrenState> {
  final ChildRepository _childRepository;

  ChildrenCubit(this._childRepository) : super(ChildrenInitial());

  Future<void> fetchChildren() async {
    emit(ChildrenLoading());
    final result = await _childRepository.getChildren();
    result.fold(
      (failure) => emit(ChildrenFailure(failure.message)),
      (children) => emit(ChildrenLoaded(children)),
    );
  }

  // ✅ ADDED a method to handle child deletion with optimistic UI updates.
  Future<void> deleteChild(int childId) async {
    if (state is! ChildrenLoaded) return;

    final currentState = state as ChildrenLoaded;
    final currentChildren = currentState.children;

    // Optimistically remove the child from the UI.
    final updatedChildren = List<BabyInfoModel>.from(currentChildren)
      ..removeWhere((child) => child.id == childId);

    emit(ChildrenLoaded(updatedChildren));

    // Make the actual API call.
    final result = await _childRepository.deleteChild(childId);

    // If the API call fails, revert the state to show the child again.
    result.fold(
      (failure) {
        emit(ChildrenFailure(failure.message)); // Show error
        emit(ChildrenLoaded(currentChildren)); // Revert list
      },
      (_) {
        // On success, do nothing. The UI is already updated.
      },
    );
  }
}
