import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:muhjaaa/cubits/auth/auth_cubit.dart';
import 'package:muhjaaa/routes/app_routes.dart';
import 'package:muhjaaa/utils/app_colors.dart';
import 'package:muhjaaa/widgets/app_drawer.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // We get the user data directly from the AuthCubit state
    final userState = context.watch<AuthCubit>().state;

    String userName = "مستخدم";
    String userEmail = "email@example.com";
    String avatarLetter = "U";

    if (userState is Authenticated) {
      final user = userState.user;
      userName = '${user.firstName ?? ''} ${user.lastName ?? ''}'.trim();
      if (userName.isEmpty) {
        userName = user.username;
      }
      userEmail = user.email;
      if (userName.isNotEmpty) {
        avatarLetter = userName[0].toUpperCase();
      }
    }

    return Scaffold(
      backgroundColor: AppColors.screenBackground,
      body: SafeArea(
        child: Column(
          children: [
            // Custom AppBar
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 10.0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.arrow_back_ios,
                      size: 20,
                      color: AppColors.darkGreyText,
                    ),
                    onPressed: () {
                      if (Navigator.canPop(context)) {
                        Navigator.pop(context);
                      }
                    },
                  ),
                  const Spacer(),
                  const Text(
                    'حسابي',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkGreyText,
                    ),
                  ),
                  const Spacer(),
                  const SizedBox(width: 30)
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    // Avatar and Name
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: AppColors.primaryRed.withOpacity(0.1),
                      child: Text(
                        avatarLetter,
                        style: const TextStyle(
                          fontSize: 48,
                          color: AppColors.primaryRed,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      userName,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      userEmail,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.lightGrey,
                      ),
                    ),
                    const SizedBox(height: 40),
                    // Navigation Tiles
                    _buildNavTile(
                      context,
                      icon: Icons.person_outline,
                      title: 'اعدادات الحساب',
                      onTap: () {
                        // ✅ This now navigates to the correct settings screen
                        Navigator.pushNamed(context, AppRoutes.accountSettings);
                      },
                    ),
                    const SizedBox(height: 16),
                    _buildNavTile(
                      context,
                      icon: Icons.support_agent_outlined,
                      title: 'الدعم الفني',
                      onTap: () {
                        // Placeholder for support action
                      },
                    ),
                    const SizedBox(height: 16),
                    _buildNavTile(
                      context,
                      icon: Icons.logout,
                      title: 'تسجيل الخروج',
                      iconColor: AppColors.primaryRed,
                      onTap: () {
                        context.read<AuthCubit>().logout();
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color iconColor = AppColors.darkGreyText,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Icon(
              Icons.arrow_back_ios,
              size: 18,
              color: AppColors.lightGrey,
            ),
            Row(
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 16),
                Icon(icon, color: iconColor),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
