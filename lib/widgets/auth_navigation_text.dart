import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:muhjaaa/utils/app_colors.dart';

class AuthNavigationText extends StatelessWidget {
  final String leadingText;
  final String linkText;
  final bool isLoading;
  final VoidCallback onLinkTap;

  const AuthNavigationText({
    super.key,
    required this.leadingText,
    required this.linkText,
    this.isLoading = false,
    required this.onLinkTap,
  });

  @override
  Widget build(BuildContext context) {
    return RichText(
      textAlign: TextAlign.center,
      text: TextSpan(
        style: const TextStyle(
          fontFamily: 'Cairo',
          fontSize: 16.0,
          fontWeight: FontWeight.w600,
        ),
        children: <TextSpan>[
          TextSpan(
            text: leadingText,
            style: const TextStyle(color: AppColors.darkGreyText),
          ),
          TextSpan(
            text: linkText,
            style: const TextStyle(color: AppColors.primaryRed),
            recognizer: TapGestureRecognizer()
              ..onTap = isLoading ? null : onLinkTap,
          ),
        ],
      ),
    );
  }
}
