part of 'add_baby_cubit.dart';

class AddBabyState extends Equatable {
  final BabyInfoModel babyInfo;
  final int currentStep;
  final AutovalidateMode autovalidateMode;
  final String? errorMessage;
  final bool isLoading;
  final bool formSubmissionSuccess;

  const AddBabyState({
    this.babyInfo = const BabyInfoModel(),
    this.currentStep = 0,
    this.autovalidateMode = AutovalidateMode.disabled,
    this.errorMessage,
    this.isLoading = false,
    this.formSubmissionSuccess = false,
  });

  // ✨ --- REFACTORED: This getter centralizes the validation logic for each step. --- ✨
  // The UI no longer needs to know the specific validation rules.
  bool get isCurrentStepValid {
    switch (currentStep) {
      case 0:
        return babyInfo.name.isNotEmpty && babyInfo.gender != Gender.unknown;
      case 1:
        return babyInfo.heightCm != null && babyInfo.weightKg != null;
      case 2:
        return babyInfo.birthDate != null;
      default:
        return false;
    }
  }

  AddBabyState copyWith({
    BabyInfoModel? babyInfo,
    int? currentStep,
    AutovalidateMode? autovalidateMode,
    String? errorMessage,
    bool? isLoading,
    bool? formSubmissionSuccess,
    bool clearErrorMessage = false,
  }) {
    return AddBabyState(
      babyInfo: babyInfo ?? this.babyInfo,
      currentStep: currentStep ?? this.currentStep,
      autovalidateMode: autovalidateMode ?? this.autovalidateMode,
      errorMessage: clearErrorMessage
          ? null
          : errorMessage ?? this.errorMessage,
      isLoading: isLoading ?? this.isLoading,
      formSubmissionSuccess:
          formSubmissionSuccess ?? this.formSubmissionSuccess,
    );
  }

  @override
  List<Object?> get props => [
    babyInfo,
    currentStep,
    autovalidateMode,
    errorMessage,
    isLoading,
    formSubmissionSuccess,
    isCurrentStepValid, // Added to props to ensure Equatable works correctly
  ];
}
