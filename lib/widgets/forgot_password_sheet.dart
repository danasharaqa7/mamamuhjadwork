import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:muhjaaa/cubits/auth/forgot_password_cubit.dart';
import 'package:muhjaaa/repositories/auth_repository.dart';
import 'package:muhjaaa/utils/app_colors.dart';
import 'package:muhjaaa/widgets/forgot_password_email_step.dart';
import 'package:muhjaaa/widgets/forgot_password_otp_step.dart';
import 'package:muhjaaa/widgets/forgot_password_reset_step.dart';

class ForgotPasswordSheet extends StatelessWidget {
  const ForgotPasswordSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      // Provide the repository to the cubit
      create: (_) => ForgotPasswordCubit(context.read<AuthRepository>()),
      child: const _ForgotPasswordSheetView(),
    );
  }
}

// Internal view that consumes the Cubit
class _ForgotPasswordSheetView extends StatefulWidget {
  const _ForgotPasswordSheetView();

  @override
  State<_ForgotPasswordSheetView> createState() =>
      _ForgotPasswordSheetViewState();
}

class _ForgotPasswordSheetViewState extends State<_ForgotPasswordSheetView> {
  final PageController _pageController = PageController();
  final TextEditingController _emailController = TextEditingController();
  late List<TextEditingController> _otpControllers;
  late List<FocusNode> _otpFocusNodes;
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    _otpControllers = List.generate(4, (_) => TextEditingController());
    _otpFocusNodes = List.generate(4, (_) => FocusNode());
  }

  @override
  void dispose() {
    _pageController.dispose();
    _emailController.dispose();
    for (var controller in _otpControllers) {
      controller.dispose();
    }
    for (var focusNode in _otpFocusNodes) {
      focusNode.dispose();
    }
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  String _getTitleForStep(ForgotPasswordStep step) {
    switch (step) {
      case ForgotPasswordStep.email:
        return "Forgot Password";
      case ForgotPasswordStep.otp:
        return "Enter 4-digit Code";
      case ForgotPasswordStep.resetPassword:
        return "Reset Password";
    }
  }

  double _getPageHeight(ForgotPasswordStep step) {
    switch (step) {
      case ForgotPasswordStep.email:
        return 280.0;
      case ForgotPasswordStep.otp:
        return 300.0;
      case ForgotPasswordStep.resetPassword:
        return 360.0;
    }
  }

  void _handlePreviousPageNavigation(
    BuildContext context,
    ForgotPasswordCubit cubit,
  ) {
    FocusScope.of(context).unfocus();
    if (cubit.state.currentStep == ForgotPasswordStep.email) {
      Navigator.of(context).pop();
    } else {
      cubit.goToPreviousStep();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ForgotPasswordCubit, ForgotPasswordState>(
      listener: (context, state) {
        // Handle success state for closing the sheet
        if (state.passwordResetSuccess) {
          if (Navigator.canPop(context)) {
            Navigator.of(context).pop();
          }
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                "Password changed successfully!",
                textAlign: TextAlign.right,
              ),
              backgroundColor: Colors.green,
            ),
          );
          return; // Stop further processing
        }

        if (state.error != null && state.error!.isNotEmpty) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(state.error!, textAlign: TextAlign.right),
                backgroundColor: Colors.red,
              ),
            );
        }

        if (_pageController.hasClients &&
            _pageController.page?.round() != state.currentStep.index) {
          _pageController.animateToPage(
            state.currentStep.index,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
        }
      },
      child: SingleChildScrollView(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Container(
          padding: const EdgeInsets.fromLTRB(20.0, 12.0, 20.0, 20.0),
          decoration: const BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(25.0),
              topRight: Radius.circular(25.0),
            ),
          ),
          child: BlocBuilder<ForgotPasswordCubit, ForgotPasswordState>(
            builder: (context, state) {
              final cubit = context.read<ForgotPasswordCubit>();
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 5,
                    margin: const EdgeInsets.only(bottom: 16.0, top: 4.0),
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  Row(
                    children: [
                      if (state.currentStep != ForgotPasswordStep.email)
                        SizedBox(
                          width: 70,
                          child: TextButton.icon(
                            icon: const Icon(
                              Icons.arrow_back_ios,
                              size: 14,
                              color: AppColors.darkGreyText,
                            ),
                            label: const Text(
                              "Back",
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 14,
                                color: AppColors.darkGreyText,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            onPressed: state.isLoading
                                ? null
                                : () => _handlePreviousPageNavigation(
                                    context,
                                    cubit,
                                  ),
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              alignment: Alignment.centerRight,
                            ),
                          ),
                        )
                      else
                        const SizedBox(width: 70),
                      Expanded(
                        child: Text(
                          _getTitleForStep(state.currentStep),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.darkGreyText,
                          ),
                        ),
                      ),
                      const SizedBox(width: 70),
                    ],
                  ),
                  const SizedBox(height: 20),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    height: _getPageHeight(state.currentStep),
                    child: PageView(
                      controller: _pageController,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        ForgotPasswordEmailStep(
                          emailController: _emailController,
                        ),
                        ForgotPasswordOtpStep(
                          otpControllers: _otpControllers,
                          otpFocusNodes: _otpFocusNodes,
                        ),
                        ForgotPasswordResetStep(
                          newPasswordController: _newPasswordController,
                          confirmPasswordController: _confirmPasswordController,
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
