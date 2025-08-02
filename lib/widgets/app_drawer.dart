import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:muhjaaa/cubits/auth/auth_cubit.dart';
import 'package:muhjaaa/cubits/children/children_cubit.dart';
import 'package:muhjaaa/models/baby_info_model.dart';
import 'package:muhjaaa/routes/app_routes.dart';
import 'package:muhjaaa/utils/app_colors.dart';
import 'package:muhjaaa/widgets/confirmation_dialog.dart'; // ✅ 1. IMPORT THE DIALOG

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  // ✅ 2. CREATE THE DIALOG TRIGGER METHOD
  void _showDeleteChildDialog(
      BuildContext context, int childId, String childName) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return ConfirmationDialog(
          title: 'Delete Child Profile',
          content:
              'Are you sure you want to delete the profile for $childName? This action cannot be undone.',
          confirmText: 'Delete',
          onConfirm: () {
            context.read<ChildrenCubit>().deleteChild(childId);
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppColors.white,
      child: Column(
        children: <Widget>[
          _buildDrawerHeader(context),
          const Divider(height: 1, indent: 16, endIndent: 16),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 16),
              children: [
                _buildDrawerItem(
                  icon: SvgPicture.asset(
                    'assets/icons/home.svg',
                    colorFilter: const ColorFilter.mode(
                      AppColors.primaryRed,
                      BlendMode.srcIn,
                    ),
                  ),
                  text: 'الصفحة الرئيسية',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, AppRoutes.main);
                  },
                ),
                _buildDrawerItem(
                  icon: SvgPicture.asset('assets/icons/Profile.svg'),
                  text: 'حسابي',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, AppRoutes.profile);
                  },
                ),
                _buildDrawerItem(
                  icon: SvgPicture.asset('assets/icons/experience.svg'),
                  text: 'تجاربي',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, AppRoutes.myExperiences);
                  },
                ),
                _buildDrawerItem(
                  icon: const Icon(
                    Icons.subscriptions_outlined,
                    color: AppColors.primaryRed,
                  ),
                  text: 'الاشتراك',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, AppRoutes.subscription);
                  },
                ),
                _buildDrawerItem(
                  icon: SvgPicture.asset('assets/icons/My_Doctors.svg'),
                  text: 'أطبائي',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, AppRoutes.myDoctors);
                  },
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                context.read<AuthCubit>().logout();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.chipBackground,
                foregroundColor: AppColors.primaryRed,
                elevation: 0,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'تسجيل الخروج',
                    style: TextStyle(
                      fontSize: 16,
                      fontFamily: 'Cairo',
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(width: 8),
                  Icon(Icons.logout, size: 22),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerHeader(BuildContext context) {
    return BlocListener<ChildrenCubit, ChildrenState>(
      listener: (context, state) {
        if (state is ChildrenFailure) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      child: BlocBuilder<ChildrenCubit, ChildrenState>(
        builder: (context, state) {
          return Container(
            padding: const EdgeInsets.only(top: 60.0, bottom: 20.0),
            child: SizedBox(
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount:
                    (state is ChildrenLoaded ? state.children.length : 0) + 1,
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return _buildAddChildButton(context);
                  }
                  if (state is ChildrenLoaded) {
                    final child = state.children[index - 1];
                    return _buildChildAvatar(child, context);
                  }
                  return const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: CircularProgressIndicator(),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildChildAvatar(BabyInfoModel profile, BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: InkWell(
        onTap: () async {
          if (profile.id != null) {
            final navigator = Navigator.of(context);
            final cubit = context.read<ChildrenCubit>();

            navigator.pop();

            final result = await navigator.pushNamed(
              AppRoutes.childDetails,
              arguments: profile.id,
            );

            if (result == true) {
              cubit.fetchChildren();
            }
          }
        },
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          alignment: Alignment.topRight,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 4, right: 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: AppColors.primaryRed,
                        width: 2.5,
                      ),
                    ),
                    child: Container(
                      width: 55,
                      height: 55,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        color: AppColors.lightPink,
                      ),
                      child: Center(
                        child: Text(
                          profile.name.isNotEmpty
                              ? profile.name.substring(0, 1)
                              : '?',
                          style: const TextStyle(
                            fontSize: 24,
                            color: AppColors.primaryRed,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    profile.name,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.darkGreyText,
                      fontFamily: 'Cairo',
                    ),
                  ),
                ],
              ),
            ),
            GestureDetector(
              // ✅ 3. CALL THE DIALOG ON DELETE
              onTap: () {
                if (profile.id != null) {
                  _showDeleteChildDialog(context, profile.id!, profile.name);
                }
              },
              child: const CircleAvatar(
                backgroundColor: AppColors.chipBackground,
                radius: 12,
                child: Icon(Icons.close, color: AppColors.chipText, size: 22),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddChildButton(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            onTap: () async {
              final navigator = Navigator.of(context);
              final cubit = context.read<ChildrenCubit>();
              navigator.pop();
              final result = await navigator.pushNamed(AppRoutes.addBaby);
              if (result == true) {
                cubit.fetchChildren();
              }
            },
            child: Container(
              width: 62,
              height: 62,
              decoration: BoxDecoration(
                color: AppColors.lightGrey20,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(
                Icons.add,
                size: 30,
                color: AppColors.primaryRed,
              ),
            ),
          ),
          const SizedBox(height: 4),
          const Text('إضافة', style: TextStyle(fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildDrawerItem({
    required Widget icon,
    required String text,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      leading: SizedBox(width: 26, height: 26, child: icon),
      title: Text(
        text,
        style: const TextStyle(
          fontSize: 15,
          fontFamily: 'Cairo',
          color: AppColors.darkGreyText,
          fontWeight: FontWeight.w600,
        ),
      ),
      trailing: const Icon(
        Icons.chevron_right,
        color: AppColors.lightGrey,
        size: 22,
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 24.0,
        vertical: 2.0,
      ),
    );
  }
}
