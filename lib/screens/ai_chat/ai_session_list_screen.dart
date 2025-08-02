// lib/screens/ai_chat/ai_session_list_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:muhjaaa/cubits/ai_session_list/ai_session_list_cubit.dart';
import 'package:muhjaaa/repositories/ai_repository.dart';
import 'package:muhjaaa/routes/app_routes.dart';
import 'package:muhjaaa/utils/app_colors.dart';
import 'package:muhjaaa/widgets/custom_app_bar.dart';

class AiSessionListScreen extends StatelessWidget {
  const AiSessionListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          AiSessionListCubit(aiRepository: context.read<AiRepository>())
            ..fetchSessions(),
      child: const _AiSessionListView(),
    );
  }
}

class _AiSessionListView extends StatelessWidget {
  const _AiSessionListView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'محادثاتي مع ماما مهجة'),
      body: BlocConsumer<AiSessionListCubit, AiSessionListState>(
        // ✅ ADDED: A listener to show snackbar on error
        listener: (context, state) {
          if (state is AiSessionListFailure) {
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
          if (state is AiSessionListLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is AiSessionListLoaded) {
            if (state.sessions.isEmpty) {
              return const Center(
                child: Text(
                  'لا توجد محادثات سابقة.\nابدئي محادثة جديدة!',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18, color: AppColors.lightGrey),
                ),
              );
            }
            return RefreshIndicator(
              onRefresh: () =>
                  context.read<AiSessionListCubit>().fetchSessions(),
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                itemCount: state.sessions.length,
                itemBuilder: (context, index) {
                  final session = state.sessions[index];
                  // ✅ WRAPPED THE CARD WITH A DISMISSIBLE WIDGET
                  return Dismissible(
                    key: Key(session.id.toString()),
                    direction: DismissDirection.startToEnd,
                    onDismissed: (_) {
                      context.read<AiSessionListCubit>().deleteSession(
                        session.id,
                      );
                    },
                    background: Container(
                      color: AppColors.primaryRed,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      alignment: Alignment.centerLeft,
                      child: const Icon(
                        Icons.delete_outline,
                        color: Colors.white,
                      ),
                    ),
                    child: Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 2,
                      child: ListTile(
                        title: Text(
                          session.title,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          'بدأت في: ${DateFormat('yyyy-MM-dd, hh:mm a').format(session.createdAt)}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.lightGrey,
                          ),
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            AppRoutes.aiChat,
                            arguments: session,
                          );
                        },
                      ),
                    ),
                  );
                },
              ),
            );
          }
          // Handle initial and failure states that don't have sessions
          if (state is AiSessionListInitial || state is AiSessionListFailure) {
            return const Center(
              child: Text(
                'لا يمكن تحميل المحادثات. حاول مرة أخرى.',
                textAlign: TextAlign.center,
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.pushNamed(context, AppRoutes.aiChat);
        },
        label: const Text('محادثة جديدة'),
        icon: const Icon(Icons.add),
        backgroundColor: AppColors.primaryRed,
      ),
    );
  }
}
