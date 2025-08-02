// lib/screens/my_experiences/my_experiences_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:muhjaaa/cubits/experience/experience_cubit.dart';
import 'package:muhjaaa/cubits/experience/experience_state.dart';
// REMOVED ExperienceRepository import as it's no longer needed here
import 'package:muhjaaa/screens/mothers_experiences/widgets/add_experience_sheet.dart';
import 'package:muhjaaa/screens/mothers_experiences/widgets/experience_post_card.dart';
import 'package:muhjaaa/utils/app_colors.dart';
import 'package:muhjaaa/widgets/custom_app_bar.dart';

// ✅ CONVERTED BACK TO A STATEFULWIDGET FOR INITSTATE
class MyExperiencesScreen extends StatefulWidget {
  const MyExperiencesScreen({super.key});

  @override
  State<MyExperiencesScreen> createState() => _MyExperiencesScreenState();
}

class _MyExperiencesScreenState extends State<MyExperiencesScreen> {
  // ✅ FETCH DATA WHEN SCREEN IS FIRST OPENED
  @override
  void initState() {
    super.initState();
    // Use the shared cubit to fetch the data for this screen
    context.read<ExperienceCubit>().fetchMyPosts();
  }

  void _showAddExperienceSheet(BuildContext context) async {
    final result = await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BlocProvider.value(
        value: context.read<ExperienceCubit>(),
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: const AddExperienceSheet(),
        ),
      ),
    );

    if (result == true && mounted) {
      // Refresh the list after successful submission
      context.read<ExperienceCubit>().fetchMyPosts();
    }
  }

  @override
  Widget build(BuildContext context) {
    // This screen no longer creates a BlocProvider
    return BlocConsumer<ExperienceCubit, ExperienceState>(
      listener: (context, state) {
        if (state.status == ExperienceStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'An error occurred'),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          appBar: const CustomAppBar(title: 'تجاربي'),
          body: _buildBody(context, state), // Pass context to builder
          floatingActionButton: FloatingActionButton(
            onPressed: () => _showAddExperienceSheet(context),
            backgroundColor: AppColors.primaryRed,
            child: state.status == ExperienceStatus.submitting
                ? const CircularProgressIndicator(color: Colors.white)
                : const Icon(Icons.add, color: Colors.white),
          ),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, ExperienceState state) {
    // Check for loading state only if the specific list for this screen is empty
    if (state.status == ExperienceStatus.loading && state.myPosts.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.myPosts.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => context.read<ExperienceCubit>().fetchMyPosts(),
        child: const SingleChildScrollView(
          physics: AlwaysScrollableScrollPhysics(),
          child: SizedBox(
            height: 400, // Give some space for the text
            child: Center(
              child: Text(
                'لم تقومي بنشر أي تجارب بعد',
                style: TextStyle(
                  fontSize: 18,
                  color: AppColors.lightGrey,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => context.read<ExperienceCubit>().fetchMyPosts(),
      child: ListView.builder(
        padding: const EdgeInsets.only(top: 8, bottom: 80),
        itemCount: state.myPosts.length,
        itemBuilder: (context, index) {
          // ✅ DISPLAY THE 'myPosts' LIST
          return ExperiencePostCard(post: state.myPosts[index]);
        },
      ),
    );
  }
}
