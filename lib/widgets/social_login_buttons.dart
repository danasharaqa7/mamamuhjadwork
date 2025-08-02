import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:muhjaaa/utils/app_colors.dart';

class SocialLoginButtons extends StatelessWidget {
  final bool isLoading;
  final VoidCallback? onGoogleTap;
  final VoidCallback? onFacebookTap;

  const SocialLoginButtons({
    super.key,
    this.isLoading = false,
    this.onGoogleTap,
    this.onFacebookTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Row(
          children: <Widget>[
            Expanded(
              child: Divider(color: AppColors.lightGrey, thickness: 0.5),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 10.0),
              child: Text(
                "أو سجل الدخول بواسطة",
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 13.0,
                  color: AppColors.darkGreyText,
                ),
              ),
            ),
            Expanded(
              child: Divider(color: AppColors.lightGrey, thickness: 0.5),
            ),
          ],
        ),
        const SizedBox(height: 25),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            InkWell(
              onTap: isLoading ? null : onGoogleTap,
              child: SvgPicture.asset(
                'assets/icons/Google.svg',
                width: 50,
                height: 50,
              ),
            ),
            const SizedBox(width: 25),
            InkWell(
              onTap: isLoading ? null : onFacebookTap,
              child: SvgPicture.asset(
                'assets/icons/Facebook.svg',
                width: 50,
                height: 50,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
