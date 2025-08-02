import 'package:equatable/equatable.dart';
import 'package:muhjaaa/models/user_model.dart';

// ✅ --- أضف 'updateSuccess' هنا --- ✅
enum ProfileStatus {
  initial,
  loading,
  success,
  failure,
  updating,
  updateSuccess,
  deleting,
}

class ProfileState extends Equatable {
  final ProfileStatus status;
  final UserModel? user;
  final String? errorMessage;
  final bool isEditing;

  const ProfileState({
    this.status = ProfileStatus.initial,
    this.user,
    this.errorMessage,
    this.isEditing = false,
  });

  ProfileState copyWith({
    ProfileStatus? status,
    UserModel? user,
    String? errorMessage,
    bool? isEditing,
  }) {
    return ProfileState(
      status: status ?? this.status,
      user: user ?? this.user,
      errorMessage: errorMessage ?? this.errorMessage,
      isEditing: isEditing ?? this.isEditing,
    );
  }

  @override
  List<Object?> get props => [status, user, errorMessage, isEditing];
}
