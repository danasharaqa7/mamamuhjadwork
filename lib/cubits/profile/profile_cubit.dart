import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:muhjaaa/cubits/auth/auth_cubit.dart';
import 'package:muhjaaa/cubits/profile/profile_state.dart';
import 'package:muhjaaa/models/user_model.dart';
import 'package:muhjaaa/repositories/auth_repository.dart';

class ProfileCubit extends Cubit<ProfileState> {
  final AuthRepository _authRepository;
  final AuthCubit _authCubit;

  ProfileCubit({
    required AuthRepository authRepository,
    required AuthCubit authCubit,
  }) : _authRepository = authRepository,
       _authCubit = authCubit,
       super(const ProfileState());

  Future<void> fetchUserProfile() async {
    emit(state.copyWith(status: ProfileStatus.loading));
    final result = await _authRepository.getUserProfile();
    if (isClosed) return;
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: ProfileStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (user) => emit(state.copyWith(status: ProfileStatus.success, user: user)),
    );
  }

  void toggleEditMode(bool isEditing) {
    emit(state.copyWith(isEditing: isEditing));
  }

  Future<void> updateUserProfile({
    required String firstName,
    required String lastName,
    required String email,
  }) async {
    emit(state.copyWith(status: ProfileStatus.updating));
    final result = await _authRepository.updateUserProfile(
      firstName: firstName,
      lastName: lastName,
      email: email,
    );
    if (isClosed) return;

    result.fold(
      (failure) {
        emit(
          state.copyWith(
            status: ProfileStatus.failure,
            errorMessage: failure.message,
          ),
        );
      },
      // ✅ --- الحل النهائي هنا --- ✅
      // نتجاهل الاستجابة من الخادم ونثق بالبيانات التي أدخلها المستخدم
      (_) {
        if (state.user == null) return;

        // 1. نبني نسخة محدثة من المستخدم محلياً لضمان صحة البيانات
        final clientUpdatedUser = state.user!.copyWith(
          firstName: firstName,
          lastName: lastName,
          email: email,
        );

        // 2. نقوم بتحديث الحالة العامة للمصادقة في التطبيق كله
        _authCubit.updateAuthenticatedUser(clientUpdatedUser);

        // 3. نصدر حالة نجاح التحديث مع البيانات الجديدة
        emit(
          state.copyWith(
            // ✨ نستخدم حالة مخصصة لإعلام الـ Listener
            status: ProfileStatus.updateSuccess,
            user: clientUpdatedUser,
            isEditing: false,
          ),
        );
      },
    );
  }

  Future<void> deleteAccount() async {
    emit(state.copyWith(status: ProfileStatus.deleting));
    final result = await _authRepository.deleteUserAccount();
    if (isClosed) return;
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: ProfileStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (_) {
        _authCubit.logout();
      },
    );
  }
}
