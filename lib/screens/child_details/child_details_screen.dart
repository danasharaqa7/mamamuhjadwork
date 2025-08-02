// lib/screens/child_details/child_details_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:muhjaaa/cubits/child_details/child_details_cubit.dart';
import 'package:muhjaaa/cubits/child_details/child_details_state.dart';
import 'package:muhjaaa/models/baby_info_model.dart';
import 'package:muhjaaa/screens/child_details/widgets/edit_child_dialog.dart';
import 'package:muhjaaa/utils/app_colors.dart';
import 'package:muhjaaa/widgets/app_drawer.dart';

class ChildDetailsScreen extends StatelessWidget {
  const ChildDetailsScreen({super.key});

  void _showEditDialog(BuildContext context, BabyInfoModel childInfo) async {
    await showDialog(
      context: context,
      builder: (_) {
        return BlocProvider.value(
          value: context.read<ChildDetailsCubit>(),
          child: EditChildDialog(childInfo: childInfo),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(),
      backgroundColor: AppColors.screenBackground,
      body: BlocConsumer<ChildDetailsCubit, ChildDetailsState>(
        listener: (context, state) {
          if (state.status == ChildDetailsStatus.failure) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(
                    state.errorMessage ?? 'An unknown error occurred',
                  ),
                  backgroundColor: Colors.red,
                ),
              );
          }
          // ✅ --- هذا الكود صحيح ومهمته إرسال الإشارة `true` للخلف --- ✅
          else if (state.status == ChildDetailsStatus.updateSuccess) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                const SnackBar(
                  content: Text('تم تحديث المعلومات بنجاح!'),
                  backgroundColor: Colors.green,
                  duration: Duration(seconds: 1),
                ),
              );
            // ننتظر قليلاً ثم نغلق الشاشة مع إرجاع `true`
            Future.delayed(const Duration(milliseconds: 500), () {
              if (context.mounted) {
                Navigator.of(context).pop(true);
              }
            });
          }
        },
        builder: (context, state) {
          return _buildBody(context, state);
        },
      ),
    );
  }

  Widget _buildBody(BuildContext context, ChildDetailsState state) {
    if (state.status == ChildDetailsStatus.loading ||
        state.status == ChildDetailsStatus.initial) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primaryRed),
      );
    }

    if (state.status == ChildDetailsStatus.failure && state.childInfo == null) {
      return Center(
        child: Text(state.errorMessage ?? 'Failed to load child details.'),
      );
    }

    if (state.childInfo != null) {
      return _ChildProfileView(
        childInfo: state.childInfo!,
        onEdit: () => _showEditDialog(context, state.childInfo!),
        isUpdating: state.status == ChildDetailsStatus.updating,
      );
    }

    return const Center(child: Text('No child details available.'));
  }
}

// _ChildProfileView and _InfoCard widgets are not shown for brevity but remain unchanged.
class _ChildProfileView extends StatelessWidget {
  final BabyInfoModel childInfo;
  final VoidCallback onEdit;
  final bool isUpdating;

  const _ChildProfileView({
    required this.childInfo,
    required this.onEdit,
    required this.isUpdating,
  });

  @override
  Widget build(BuildContext context) {
    String getAgeInDays() {
      if (childInfo.birthDate == null) return '';
      final days = DateTime.now().difference(childInfo.birthDate!).inDays;
      return '$days يوم';
    }

    return SafeArea(
      child: Column(
        children: [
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
                    color: AppColors.darkGreyText,
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
                const Text(
                  'حساب طفلي',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkGreyText,
                  ),
                ),
                isUpdating
                    ? const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8.0),
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : TextButton(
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
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 20),
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: AppColors.lightPink,
                    child: Text(
                      childInfo.name.isNotEmpty ? childInfo.name[0] : 'C',
                      style: const TextStyle(
                        fontSize: 48,
                        color: AppColors.primaryRed,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    childInfo.name,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.lightGrey20,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      getAgeInDays(),
                      style: const TextStyle(
                        color: AppColors.darkGreyText,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  Row(
                    children: [
                      Expanded(
                        child: _InfoCard(
                          label: 'الطول',
                          value: childInfo.heightCm != null
                              ? '${childInfo.heightCm} سم'
                              : 'N/A',
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _InfoCard(
                          label: 'الوزن',
                          value: childInfo.weightKg != null
                              ? '${childInfo.weightKg} كغم'
                              : 'N/A',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _InfoCard(
                          label: 'فصيلة الدم',
                          value: childInfo.bloodType ?? 'N/A',
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _InfoCard(
                          label: 'الجنس',
                          value: childInfo.gender == Gender.male
                              ? 'ذكر'
                              : 'أنثى',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: SwitchListTile(
                      title: const Text(
                        'حالة صحية خاصة؟',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      value: childInfo.hasSpecialCondition,
                      onChanged: null,
                      activeColor: AppColors.primaryRed,
                      inactiveTrackColor: AppColors.lightGrey20,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.all(12),
                      backgroundColor: AppColors.primaryRed.withOpacity(0.9),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'تتبعي نمو طفلك الآن',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ElevatedButton(
                          onPressed: () {},
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.white,
                            foregroundColor: AppColors.primaryRed,
                            shape: const StadiumBorder(),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 40,
                              vertical: 8,
                            ),
                          ),
                          child: const Text(
                            'ابدأي الآن',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String label;
  final String value;
  const _InfoCard({required this.label, required this.value});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
        ],
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.darkGreyText,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.primaryRed,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
