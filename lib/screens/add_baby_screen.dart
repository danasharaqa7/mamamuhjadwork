// lib/screens/add_baby_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:muhjaaa/cubits/add_baby/add_baby_cubit.dart';
import 'package:muhjaaa/screens/steps/baby_step_birth_details.dart';
import 'package:muhjaaa/screens/steps/baby_step_gender_name.dart';
import 'package:muhjaaa/screens/steps/baby_step_physical_info.dart';
import 'package:muhjaaa/utils/app_colors.dart';
import 'package:muhjaaa/widgets/confirmation_dialog.dart';

class AddBabyScreen extends StatefulWidget {
  const AddBabyScreen({super.key});

  @override
  State<AddBabyScreen> createState() => _AddBabyScreenState();
}

class _AddBabyScreenState extends State<AddBabyScreen> {
  final PageController _pageController = PageController();
  final List<GlobalKey<FormState>> _formKeys = [
    GlobalKey<FormState>(),
    GlobalKey<FormState>(),
    GlobalKey<FormState>(),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onNextPressed(BuildContext context) {
    context.read<AddBabyCubit>().nextStep();
  }

  // ✅ THE FIX IS APPLIED HERE
  void _showCancelDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return ConfirmationDialog(
          title: 'إلغاء الإضافة',
          content: 'هل أنتِ متأكدة من رغبتك في الخروج؟ لن يتم حفظ أي بيانات.',
          confirmText: 'خروج',
          cancelText: 'متابعة',
          onConfirm: () {
            Navigator.of(context).pop();
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.screenBackground,
      body: BlocConsumer<AddBabyCubit, AddBabyState>(
        listenWhen: (previous, current) {
          return previous.currentStep != current.currentStep ||
              previous.formSubmissionSuccess != current.formSubmissionSuccess ||
              (previous.errorMessage != current.errorMessage &&
                  current.errorMessage != null);
        },
        listener: (context, state) {
          if (state.currentStep != _pageController.page?.round()) {
            _pageController.animateToPage(
              state.currentStep,
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeInOut,
            );
          }
          if (state.formSubmissionSuccess) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(
                    state.errorMessage ?? "تمت إضافة الطفل بنجاح!",
                    textAlign: TextAlign.right,
                  ),
                  backgroundColor: Colors.green,
                ),
              );
            Navigator.of(context).pop(true);
            return;
          }

          if (state.errorMessage != null && state.errorMessage!.isNotEmpty) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(
                    state.errorMessage!,
                    textAlign: TextAlign.right,
                  ),
                  backgroundColor: Colors.red,
                ),
              );
            context.read<AddBabyCubit>().emit(
                  state.copyWith(clearErrorMessage: true),
                );
          }
        },
        builder: (context, state) {
          return SafeArea(
            child: AbsorbPointer(
              absorbing: state.isLoading,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(
                      top: 20.0,
                      left: 16,
                      right: 16,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if (state.currentStep > 0)
                          IconButton(
                            icon: const Icon(
                              Icons.arrow_back_ios,
                              color: AppColors.primaryRed,
                              size: 20,
                            ),
                            onPressed: () =>
                                context.read<AddBabyCubit>().previousStep(),
                          )
                        else
                          const SizedBox(width: 48),
                        const Text(
                          "معلومات الطفل",
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppColors.darkGreyText,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.close,
                            color: AppColors.darkGreyText,
                            size: 28,
                          ),
                          onPressed: () => _showCancelDialog(context),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: PageView(
                      controller: _pageController,
                      physics: const NeverScrollableScrollPhysics(),
                      children: <Widget>[
                        BabyStepGenderName(formKey: _formKeys[0]),
                        BabyStepPhysicalInfo(formKey: _formKeys[1]),
                        BabyStepBirthDetails(formKey: _formKeys[2]),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: ElevatedButton(
                      onPressed: () => _onNextPressed(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryRed,
                        minimumSize: const Size(double.infinity, 50),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: state.isLoading
                          ? const SizedBox(
                              height: 24,
                              width: 24,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 3,
                              ),
                            )
                          : Text(
                              state.currentStep ==
                                      context.read<AddBabyCubit>().totalSteps -
                                          1
                                  ? "حفظ المعلومات"
                                  : "التالي",
                              style: const TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 18,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
