// lib/screens/mothers_experiences/mothers_experiences_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:muhjaaa/cubits/experience/experience_cubit.dart';
import 'package:muhjaaa/cubits/experience/experience_state.dart';
import 'package:muhjaaa/screens/mothers_experiences/widgets/add_experience_sheet.dart';
import 'package:muhjaaa/screens/mothers_experiences/widgets/experience_post_card.dart';
import 'package:muhjaaa/utils/app_colors.dart';
import 'package:muhjaaa/widgets/app_drawer.dart';
import 'package:muhjaaa/widgets/custom_app_bar.dart';

class MothersExperiencesScreen extends StatefulWidget {
  const MothersExperiencesScreen({super.key});

  @override
  State<MothersExperiencesScreen> createState() =>
      _MothersExperiencesScreenState();
}

class _MothersExperiencesScreenState extends State<MothersExperiencesScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    // Fetch data only when this screen is first initialized
    context.read<ExperienceCubit>().fetchApprovedPosts();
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
      context.read<ExperienceCubit>().fetchApprovedPosts();
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Needed for AutomaticKeepAliveClientMixin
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
          drawer: const AppDrawer(),
          appBar: CustomAppBar(
            title: 'تجارب الأمهات',
            leading: Builder(
              builder: (context) {
                return IconButton(
                  icon: const Icon(Icons.menu, color: AppColors.primaryRed),
                  onPressed: () => Scaffold.of(context).openDrawer(),
                );
              },
            ),
          ),
          body: RefreshIndicator(
              onRefresh: () =>
                  context.read<ExperienceCubit>().fetchApprovedPosts(),
              child: _buildBody(context, state)),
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
    if (state.status == ExperienceStatus.loading &&
        state.approvedPosts.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.approvedPosts.isEmpty) {
      return const Center(
        child: Text(
          'لا توجد تجارب لعرضها حالياً',
          style: TextStyle(fontSize: 18, color: AppColors.lightGrey),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.only(top: 8, bottom: 80),
      itemCount: state.approvedPosts.length,
      itemBuilder: (context, index) {
        return ExperiencePostCard(post: state.approvedPosts[index]);
      },
    );
  }
}
