// lib/screens/doctor_list/doctor_list_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:muhjaaa/cubits/doctors/doctors_cubit.dart';
import 'package:muhjaaa/cubits/doctors/doctors_state.dart';
import 'package:muhjaaa/screens/doctor_list/widgets/doctor_grid_card.dart';
import 'package:muhjaaa/screens/doctor_list/widgets/filter_button.dart';
import 'package:muhjaaa/utils/app_colors.dart';
import 'package:muhjaaa/widgets/app_drawer.dart';

// ✅ STEP 1: CONVERT TO STATEFULWIDGET
class DoctorListScreen extends StatefulWidget {
  const DoctorListScreen({super.key});

  @override
  State<DoctorListScreen> createState() => _DoctorListScreenState();
}

// ✅ STEP 2: MIXIN AutomaticKeepAliveClientMixin
class _DoctorListScreenState extends State<DoctorListScreen>
    with AutomaticKeepAliveClientMixin {
  // ✅ STEP 3: IMPLEMENT THE MIXIN'S REQUIREMENTS
  @override
  bool get wantKeepAlive => true; // This tells Flutter to keep the state

  @override
  void initState() {
    super.initState();
    // ✅ STEP 4: FETCH DATA ON INIT
    // This now only runs ONCE when the tab is first visited.
    context.read<DoctorsCubit>().fetchDoctors('human');
  }

  @override
  Widget build(BuildContext context) {
    // ✅ STEP 5: CALL SUPER.BUILD FOR THE MIXIN
    super.build(context); // Important for AutomaticKeepAliveClientMixin

    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: const Text('الأطباء والأخصائيين'),
        centerTitle: true,
        leading: Builder(
          builder: (context) {
            return IconButton(
              icon: const Icon(Icons.menu),
              onPressed: () {
                Scaffold.of(context).openDrawer();
              },
            );
          },
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          children: [
            TextField(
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
            const SizedBox(height: 16),
            BlocBuilder<DoctorsCubit, DoctorsState>(
              builder: (context, state) {
                String currentCategory = 'human';
                if (state is DoctorsSuccess) {
                  currentCategory = state.selectedCategory;
                }
                return Row(
                  children: [
                    FilterButton(
                      label: 'أطباء',
                      isSelected: currentCategory == 'human',
                      onPressed: () =>
                          context.read<DoctorsCubit>().fetchDoctors('human'),
                    ),
                    const SizedBox(width: 10),
                    FilterButton(
                      label: 'أخصائيين',
                      isSelected: currentCategory == 'specialists',
                      onPressed: () => context
                          .read<DoctorsCubit>()
                          .fetchDoctors('specialists'),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 16),
            Expanded(
              child: BlocBuilder<DoctorsCubit, DoctorsState>(
                builder: (context, state) {
                  if (state is DoctorsLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (state is DoctorsFailure) {
                    return Center(
                      child: Text(state.message, textAlign: TextAlign.center),
                    );
                  }
                  if (state is DoctorsSuccess) {
                    if (state.doctors.isEmpty) {
                      return const Center(
                        child: Text("لا يوجد أطباء في هذه الفئة حاليًا"),
                      );
                    }
                    return RefreshIndicator(
                      onRefresh: () async => context
                          .read<DoctorsCubit>()
                          .fetchDoctors(state.selectedCategory),
                      child: GridView.builder(
                        padding: const EdgeInsets.symmetric(vertical: 4.0),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 0.7,
                        ),
                        itemCount: state.doctors.length,
                        itemBuilder: (context, index) {
                          return DoctorGridCard(doctor: state.doctors[index]);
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
      ),
    );
  }
}
