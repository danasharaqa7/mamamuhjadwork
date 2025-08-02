import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:muhjaaa/models/baby_info_model.dart';
import 'package:muhjaaa/repositories/child_repository.dart';

part 'add_baby_state.dart';

class AddBabyCubit extends Cubit<AddBabyState> {
  final ChildRepository _childRepository;
  AddBabyCubit(this._childRepository) : super(const AddBabyState());

  final int totalSteps = 3;

  // Methods to update state remain the same...
  void updateName(String name) => emit(
    state.copyWith(
      babyInfo: state.babyInfo.copyWith(name: name),
      clearErrorMessage: true,
    ),
  );
  void updateGender(Gender gender) => emit(
    state.copyWith(
      babyInfo: state.babyInfo.copyWith(gender: gender),
      clearErrorMessage: true,
    ),
  );
  void updateLength(String length) => emit(
    state.copyWith(
      babyInfo: state.babyInfo.copyWith(heightCm: double.tryParse(length)),
      clearErrorMessage: true,
    ),
  );
  void updateWeight(String weight) => emit(
    state.copyWith(
      babyInfo: state.babyInfo.copyWith(weightKg: double.tryParse(weight)),
      clearErrorMessage: true,
    ),
  );
  void updateBloodType(String bloodType) => emit(
    state.copyWith(
      babyInfo: state.babyInfo.copyWith(bloodType: bloodType),
      clearErrorMessage: true,
    ),
  );
  void updateBirthDate(DateTime birthDate) => emit(
    state.copyWith(
      babyInfo: state.babyInfo.copyWith(birthDate: birthDate),
      clearErrorMessage: true,
    ),
  );
  void toggleSpecialCondition(bool hasCondition) => emit(
    state.copyWith(
      babyInfo: state.babyInfo.copyWith(hasSpecialCondition: hasCondition),
      clearErrorMessage: true,
    ),
  );

  // ✨ --- REFACTORED: This method is now much cleaner. --- ✨
  // It checks the `isCurrentStepValid` getter from the state to decide whether to proceed.
  void nextStep() {
    // First, ensure that any user interaction triggers validation feedback.
    emit(state.copyWith(autovalidateMode: AutovalidateMode.onUserInteraction));

    // Now, check if the current step is valid using our new getter.
    if (state.isCurrentStepValid) {
      if (state.currentStep < totalSteps - 1) {
        // If it's valid and not the last step, move to the next step.
        emit(
          state.copyWith(
            currentStep: state.currentStep + 1,
            autovalidateMode: AutovalidateMode.disabled,
            clearErrorMessage: true,
          ),
        );
      } else {
        // If it's valid and it IS the last step, submit the form.
        submitBabyInfo();
      }
    } else {
      // If not valid, emit an error message. The UI will show this.
      emit(
        state.copyWith(
          errorMessage: "الرجاء إكمال جميع الحقول المطلوبة",
          clearErrorMessage: false,
        ),
      );
    }
  }

  void previousStep() {
    if (state.currentStep > 0) {
      emit(
        state.copyWith(
          currentStep: state.currentStep - 1,
          autovalidateMode: AutovalidateMode.disabled,
          clearErrorMessage: true,
        ),
      );
    }
  }

  Future<void> submitBabyInfo() async {
    emit(state.copyWith(isLoading: true, clearErrorMessage: true));

    final result = await _childRepository.createChild(state.babyInfo);

    result.fold(
      (failure) =>
          emit(state.copyWith(isLoading: false, errorMessage: failure.message)),
      (_) => emit(
        state.copyWith(
          isLoading: false,
          formSubmissionSuccess: true,
          errorMessage: "تمت إضافة الطفل بنجاح!",
        ),
      ),
    );
  }
}
