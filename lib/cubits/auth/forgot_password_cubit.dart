import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:muhjaaa/repositories/auth_repository.dart';

part 'forgot_password_state.dart';

class ForgotPasswordCubit extends Cubit<ForgotPasswordState> {
  final AuthRepository _authRepository;

  ForgotPasswordCubit(this._authRepository)
    : super(const ForgotPasswordState());

  void submitEmail(String email) async {
    if (state.isLoading) return;

    if (email.isEmpty || !RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(email)) {
      emit(
        state.copyWith(
          error: "الرجاء إدخال بريد إلكتروني صحيح",
          clearError: false,
        ),
      );
      return;
    }

    emit(state.copyWith(isLoading: true, email: email, clearError: true));
    final result = await _authRepository.sendPasswordResetCode(email);

    // ✅ --- فحص الأمان --- ✅
    // قبل إصدار الحالة الجديدة، نتأكد من أن الـ Cubit لم يتم إغلاقه
    if (isClosed) return;

    result.fold(
      (failure) =>
          emit(state.copyWith(isLoading: false, error: failure.message)),
      (_) => emit(
        state.copyWith(currentStep: ForgotPasswordStep.otp, isLoading: false),
      ),
    );
  }

  void submitOtp(String otp) {
    if (otp.length != 4) {
      emit(
        state.copyWith(
          error: "الرجاء إدخال الرمز المكون من 4 أرقام",
          clearError: false,
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        otpCode: otp,
        currentStep: ForgotPasswordStep.resetPassword,
        clearError: true,
      ),
    );
  }

  void submitNewPassword(String newPassword, String confirmPassword) async {
    if (state.isLoading) return;

    if (newPassword.isEmpty || confirmPassword.isEmpty) {
      emit(state.copyWith(error: "الرجاء ملء كلا الحقلين", clearError: false));
      return;
    }
    if (newPassword.length < 6) {
      emit(
        state.copyWith(
          error: "يجب أن لا تقل كلمة المرور عن 6 أحرف",
          clearError: false,
        ),
      );
      return;
    }
    if (newPassword != confirmPassword) {
      emit(
        state.copyWith(error: "كلمتا المرور غير متطابقتين", clearError: false),
      );
      return;
    }

    emit(
      state.copyWith(
        isLoading: true,
        clearError: true,
        passwordResetSuccess: false,
      ),
    );

    final result = await _authRepository.resetPassword(
      email: state.email,
      code: state.otpCode,
      newPassword: newPassword,
    );

    // ✅ --- فحص الأمان --- ✅
    if (isClosed) return;

    result.fold(
      (failure) =>
          emit(state.copyWith(isLoading: false, error: failure.message)),
      (_) {
        emit(state.copyWith(isLoading: false, passwordResetSuccess: true));
      },
    );
  }

  void goToPreviousStep() {
    if (state.isLoading) return;
    emit(state.copyWith(passwordResetSuccess: false, clearError: true));
    switch (state.currentStep) {
      case ForgotPasswordStep.otp:
        emit(state.copyWith(currentStep: ForgotPasswordStep.email));
        break;
      case ForgotPasswordStep.resetPassword:
        emit(state.copyWith(currentStep: ForgotPasswordStep.otp));
        break;
      case ForgotPasswordStep.email:
        break;
    }
  }

  void toggleNewPasswordVisibility() {
    if (state.isLoading) return;
    emit(state.copyWith(isNewPasswordVisible: !state.isNewPasswordVisible));
  }

  void toggleConfirmPasswordVisibility() {
    if (state.isLoading) return;
    emit(
      state.copyWith(isConfirmPasswordVisible: !state.isConfirmPasswordVisible),
    );
  }
}
