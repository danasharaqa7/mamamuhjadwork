part of 'forgot_password_cubit.dart';

enum ForgotPasswordStep { email, otp, resetPassword }

class ForgotPasswordState extends Equatable {
  final ForgotPasswordStep currentStep;
  final bool isNewPasswordVisible;
  final bool isConfirmPasswordVisible;
  final bool isLoading;
  final String? error;
  final String email;
  final String otpCode; // Added to hold the OTP
  final bool passwordResetSuccess; // Added for the listener

  const ForgotPasswordState({
    this.currentStep = ForgotPasswordStep.email,
    this.isNewPasswordVisible = false,
    this.isConfirmPasswordVisible = false,
    this.isLoading = false,
    this.error,
    this.email = '',
    this.otpCode = '',
    this.passwordResetSuccess = false,
  });

  ForgotPasswordState copyWith({
    ForgotPasswordStep? currentStep,
    bool? isNewPasswordVisible,
    bool? isConfirmPasswordVisible,
    bool? isLoading,
    String? error,
    bool clearError = false,
    String? email,
    String? otpCode,
    bool? passwordResetSuccess,
  }) {
    return ForgotPasswordState(
      currentStep: currentStep ?? this.currentStep,
      isNewPasswordVisible: isNewPasswordVisible ?? this.isNewPasswordVisible,
      isConfirmPasswordVisible:
          isConfirmPasswordVisible ?? this.isConfirmPasswordVisible,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : error ?? this.error,
      email: email ?? this.email,
      otpCode: otpCode ?? this.otpCode,
      passwordResetSuccess: passwordResetSuccess ?? this.passwordResetSuccess,
    );
  }

  @override
  List<Object?> get props => [
    currentStep,
    isNewPasswordVisible,
    isConfirmPasswordVisible,
    isLoading,
    error,
    email,
    otpCode,
    passwordResetSuccess,
  ];
}
