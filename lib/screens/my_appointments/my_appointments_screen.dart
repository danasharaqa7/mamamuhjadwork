// lib/screens/my_appointments/my_appointments_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:muhjaaa/cubits/my_appointments/my_appointments_cubit.dart';
import 'package:muhjaaa/cubits/my_appointments/my_appointments_state.dart';
import 'package:muhjaaa/screens/doctor_list/widgets/filter_button.dart';
import 'package:muhjaaa/screens/my_appointments/widgets/appointment_list_item.dart';
import 'package:muhjaaa/utils/app_colors.dart';
import 'package:muhjaaa/widgets/app_drawer.dart';
import 'package:muhjaaa/widgets/custom_app_bar.dart';
import 'package:muhjaaa/widgets/confirmation_dialog.dart';

// ✅ STEP 1: CONVERT TO STATEFULWIDGET
class MyAppointmentsScreen extends StatefulWidget {
  const MyAppointmentsScreen({super.key});

  @override
  State<MyAppointmentsScreen> createState() => _MyAppointmentsScreenState();
}

// ✅ STEP 2: MIXIN AutomaticKeepAliveClientMixin
class _MyAppointmentsScreenState extends State<MyAppointmentsScreen>
    with AutomaticKeepAliveClientMixin {
  // ✅ STEP 3: IMPLEMENT THE MIXIN'S REQUIREMENTS
  @override
  bool get wantKeepAlive => true; // This tells Flutter to keep the state

  @override
  void initState() {
    super.initState();
    // ✅ STEP 4: FETCH DATA ONCE WHEN THE WIDGET IS FIRST CREATED
    context.read<MyAppointmentsCubit>().fetchAppointments(category: 'user');
  }

  void _showDeleteAppointmentDialog(BuildContext context, int appointmentId) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return ConfirmationDialog(
          title: 'حذف الموعد',
          content: 'هل أنت متأكد من رغبتك في حذف هذا الموعد بشكل نهائي؟',
          confirmText: 'حذف',
          onConfirm: () {
            context
                .read<MyAppointmentsCubit>()
                .deleteAppointment(appointmentId);
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // ✅ STEP 5: CALL SUPER.BUILD FOR THE MIXIN
    super.build(context);

    // The rest of the build method remains the same
    return Scaffold(
      drawer: const AppDrawer(),
      appBar: CustomAppBar(
        title: 'مواعيـدي',
        leading: Builder(
          builder: (context) {
            return IconButton(
              icon: const Icon(Icons.menu, color: AppColors.primaryRed),
              onPressed: () => Scaffold.of(context).openDrawer(),
            );
          },
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 24.0,
              vertical: 16,
            ),
            child: BlocBuilder<MyAppointmentsCubit, MyAppointmentsState>(
              builder: (context, state) {
                String currentCategory = 'user';
                if (state is MyAppointmentsSuccess) {
                  currentCategory = state.selectedCategory;
                }
                return Row(
                  children: [
                    FilterButton(
                      label: 'الأطباء',
                      isSelected: currentCategory == 'doctors',
                      onPressed: () => context
                          .read<MyAppointmentsCubit>()
                          .fetchAppointments(category: 'doctors'),
                    ),
                    const SizedBox(width: 10),
                    FilterButton(
                      label: 'الأخصائيين',
                      isSelected: currentCategory == 'user',
                      onPressed: () => context
                          .read<MyAppointmentsCubit>()
                          .fetchAppointments(category: 'user'),
                    ),
                  ],
                );
              },
            ),
          ),
          Expanded(
            child: BlocConsumer<MyAppointmentsCubit, MyAppointmentsState>(
              listener: (context, state) {
                if (state is MyAppointmentsFailure) {
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        content: Text(state.message),
                        backgroundColor: Colors.red,
                      ),
                    );
                }
              },
              builder: (context, state) {
                if (state is MyAppointmentsLoading ||
                    state is MyAppointmentsInitial) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state is MyAppointmentsSuccess) {
                  if (state.appointments.isEmpty) {
                    return const Center(
                      child: Text(
                        'لا يوجد لديك مواعيد في هذا القسم',
                        style: TextStyle(
                          fontSize: 16,
                          color: AppColors.lightGrey,
                        ),
                      ),
                    );
                  }
                  return RefreshIndicator(
                    onRefresh: () => context
                        .read<MyAppointmentsCubit>()
                        .fetchAppointments(category: state.selectedCategory),
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      itemCount: state.appointments.length,
                      itemBuilder: (context, index) {
                        final appointment = state.appointments[index];
                        return AppointmentListItem(
                          appointment: appointment,
                          onDelete: () => _showDeleteAppointmentDialog(
                              context, appointment.id),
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
