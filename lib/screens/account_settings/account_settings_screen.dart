import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:muhjaaa/cubits/children/children_cubit.dart';
import 'package:muhjaaa/cubits/profile/profile_cubit.dart';
import 'package:muhjaaa/cubits/profile/profile_state.dart';
import 'package:muhjaaa/models/baby_info_model.dart';
import 'package:muhjaaa/routes/app_routes.dart';
import 'package:muhjaaa/screens/account_settings/widgets/edit_profile_dialog.dart';
import 'package:muhjaaa/utils/app_colors.dart';
import 'package:muhjaaa/widgets/confirmation_dialog.dart'; // ✅ 1. IMPORT THE DIALOG

class AccountSettingsScreen extends StatelessWidget {
  const AccountSettingsScreen({super.key});

  void _showEditProfileDialog(BuildContext context, ProfileState state) {
    if (state.user != null) {
      showDialog(
        context: context,
        barrierDismissible: state.status != ProfileStatus.updating,
        builder: (_) => BlocProvider.value(
          value: context.read<ProfileCubit>(),
          child: EditProfileDialog(user: state.user!),
        ),
      );
    }
  }

  // ✅ 2. CREATE THE ACCOUNT DELETION DIALOG METHOD
  void _showDeleteAccountDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return ConfirmationDialog(
          title: 'Delete Account',
          content:
              'Are you absolutely sure you want to permanently delete your account? All of your data will be lost.',
          confirmText: 'Delete My Account',
          onConfirm: () {
            context.read<ProfileCubit>().deleteAccount();
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.screenBackground,
      body: BlocConsumer<ProfileCubit, ProfileState>(
        listener: (context, state) {
          if (state.status == ProfileStatus.updateSuccess) {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            }
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                const SnackBar(
                  content: Text('تم تحديث المعلومات بنجاح!'),
                  backgroundColor: Colors.green,
                ),
              );
          } else if (state.status == ProfileStatus.failure) {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            }
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(state.errorMessage ?? 'An error occurred'),
                  backgroundColor: Colors.red,
                ),
              );
          }
        },
        builder: (context, state) {
          if (state.status == ProfileStatus.loading && state.user == null) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primaryRed),
            );
          }

          final user = state.user;
          final avatarLetter = user?.firstName?.isNotEmpty == true
              ? user!.firstName![0].toUpperCase()
              : 'U';

          return SafeArea(
            child: Column(
              children: [
                _buildAppBar(
                  context,
                  () => _showEditProfileDialog(context, state),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Column(
                      children: [
                        const SizedBox(height: 20),
                        CircleAvatar(
                          radius: 50,
                          backgroundColor: AppColors.primaryRed.withOpacity(
                            0.1,
                          ),
                          child: Text(
                            avatarLetter,
                            style: const TextStyle(
                              fontSize: 48,
                              color: AppColors.primaryRed,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),
                        _buildSectionTitle(
                          'معلوماتك الشخصية',
                          AppColors.primaryRed,
                        ),
                        const SizedBox(height: 12),
                        _buildInfoTextField(
                          label: 'اسم المستخدم',
                          value: user?.username ?? '',
                        ),
                        const SizedBox(height: 12),
                        _buildInfoTextField(
                          label: 'الاسم الأول',
                          value: user?.firstName ?? '',
                        ),
                        const SizedBox(height: 12),
                        _buildInfoTextField(
                          label: 'اسم العائلة',
                          value: user?.lastName ?? '',
                        ),
                        const SizedBox(height: 12),
                        _buildInfoTextField(
                          label: 'البريد الالكتروني',
                          value: user?.email ?? '',
                        ),
                        const SizedBox(height: 32),
                        _buildSectionTitle('أطفالي', AppColors.darkGreyText),
                        const SizedBox(height: 12),
                        _buildChildrenList(context),

                        // ✅ 3. ADD THE DELETE ACCOUNT BUTTON
                        const SizedBox(height: 40),
                        ElevatedButton(
                          onPressed: () => _showDeleteAccountDialog(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red[100],
                            foregroundColor: Colors.red[800],
                            elevation: 0,
                          ),
                          child: const Text('Delete Account'),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildAppBar(BuildContext context, VoidCallback onEdit) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(
              Icons.arrow_back_ios,
              size: 20,
              color: AppColors.darkGreyText,
            ),
            onPressed: () => Navigator.pop(context),
          ),
          const Text(
            'إعدادات الحساب',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.darkGreyText,
            ),
          ),
          TextButton(
            onPressed: onEdit,
            child: const Text(
              'تعديل',
              style: TextStyle(
                color: AppColors.primaryRed,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, Color color) {
    return Align(
      alignment: Alignment.centerRight,
      child: Text(
        title,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }

  Widget _buildInfoTextField({required String label, required String value}) {
    return TextFormField(
      key: ValueKey('$label-$value'),
      initialValue: value,
      readOnly: true,
      textAlign: TextAlign.left,
      decoration: InputDecoration(
        filled: true,
        fillColor: AppColors.searchBarBg,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        label: Align(
          alignment: Alignment.centerRight,
          child: Text(
            label,
            style: const TextStyle(
              color: AppColors.darkGreyText,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _buildChildrenList(BuildContext context) {
    return BlocBuilder<ChildrenCubit, ChildrenState>(
      builder: (context, state) {
        if (state is ChildrenLoading) {
          return const CircularProgressIndicator();
        }
        if (state is ChildrenLoaded) {
          if (state.children.isEmpty) {
            return const Text('لا يوجد أطفال مضافون');
          }
          return ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: state.children.length,
            itemBuilder: (context, index) {
              final child = state.children[index];
              return _buildChildTile(context, child);
            },
            separatorBuilder: (context, index) => const SizedBox(height: 12),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildChildTile(BuildContext context, BabyInfoModel child) {
    return GestureDetector(
      onTap: () {
        if (child.id != null) {
          Navigator.pushNamed(
            context,
            AppRoutes.childDetails,
            arguments: child.id,
          );
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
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
            Text(
              child.name,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
