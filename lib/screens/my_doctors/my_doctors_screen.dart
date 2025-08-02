// lib/screens/my_doctors/my_doctors_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:muhjaaa/cubits/my_doctors/my_doctors_cubit.dart';
import 'package:muhjaaa/cubits/my_doctors/my_doctors_state.dart';
import 'package:muhjaaa/screens/my_doctors/widgets/followed_doctor_tile.dart';
import 'package:muhjaaa/utils/app_colors.dart';
import 'package:muhjaaa/widgets/custom_app_bar.dart';

// ✅ --- تم إرجاعها إلى StatelessWidget --- ✅
class MyDoctorsScreen extends StatelessWidget {
  const MyDoctorsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'أطبائي'),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'البحث...',
                prefixIcon: const Icon(
                  Icons.search,
                  color: AppColors.lightGrey,
                ),
                filled: true,
                fillColor: AppColors.searchBarBg,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          Expanded(
            child: BlocBuilder<MyDoctorsCubit, MyDoctorsState>(
              builder: (context, state) {
                if (state is MyDoctorsLoading || state is MyDoctorsInitial) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state is MyDoctorsFailure) {
                  return Center(child: Text(state.message));
                }
                if (state is MyDoctorsLoaded) {
                  if (state.doctors.isEmpty) {
                    return const Center(
                      child: Text('أنت لا تتابع أي أطباء حالياً'),
                    );
                  }
                  return RefreshIndicator(
                    onRefresh: () async =>
                        context.read<MyDoctorsCubit>().fetchFollowedDoctors(),
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      itemCount: state.doctors.length,
                      itemBuilder: (context, index) {
                        final doctor = state.doctors[index];
                        return FollowedDoctorTile(
                          doctor: doctor,
                          onUnfollow: () => context
                              .read<MyDoctorsCubit>()
                              .unfollowDoctor(doctor.id.toString()),
                        );
                      },
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }
}
