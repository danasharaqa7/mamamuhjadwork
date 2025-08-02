// lib/cubits/auth/auth_cubit.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:muhjaaa/models/user_model.dart';
import 'package:muhjaaa/repositories/auth_repository.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository _authRepository;

  AuthCubit({required AuthRepository authRepository})
      : _authRepository = authRepository,
        super(AuthInitial());

  // ✅ --- أضفنا هذه الدالة الجديدة --- ✅
  // This method allows other parts of the app (like ProfileCubit)
  // to directly update the user's state without a network refetch.
  void updateAuthenticatedUser(UserModel updatedUser) {
    if (state is Authenticated) {
      emit(Authenticated(updatedUser));
    }
  }

  Future<void> checkAuthStatus() async {
    emit(AuthLoading());
    final result = await _authRepository.checkAuthStatus();
    if (isClosed) return; // ✅ FIX ADDED
    result.fold(
      (failure) => emit(Unauthenticated()),
      (user) => emit(Authenticated(user)),
    );
  }

  Future<void> login(String username, String password) async {
    emit(AuthLoading());
    final result = await _authRepository.login(username, password);
    if (isClosed) return; // ✅ FIX ADDED
    result.fold(
      (failure) => emit(AuthFailure(failure.message)),
      (user) => emit(Authenticated(user)),
    );
  }

  Future<void> signup({
    required String username,
    required String email,
    required String password,
    String? firstName,
    String? lastName,
  }) async {
    emit(AuthLoading());
    final result = await _authRepository.signup(
      username: username,
      email: email,
      password: password,
      firstName: firstName,
      lastName: lastName,
    );
    if (isClosed) return; // ✅ FIX ADDED
    result.fold(
      (failure) => emit(AuthFailure(failure.message)),
      (user) => emit(Authenticated(user)),
    );
  }

  Future<void> signInWithGoogle() async {
    emit(AuthLoading());
    final result = await _authRepository.signInWithGoogle();
    if (isClosed) return; // ✅ FIX ADDED
    result.fold(
      (failure) => emit(AuthFailure(failure.message)),
      (user) => emit(Authenticated(user)),
    );
  }

  Future<void> logout() async {
    emit(AuthLoading());
    await _authRepository.logout();
    if (isClosed) return; // ✅ FIX ADDED
    emit(Unauthenticated());
  }
}
