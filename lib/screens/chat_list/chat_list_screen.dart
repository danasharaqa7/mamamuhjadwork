// lib/screens/chat_list/chat_list_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:muhjaaa/cubits/chat_list/chat_list_cubit.dart';
import 'package:muhjaaa/cubits/chat_list/chat_list_state.dart';
import 'package:muhjaaa/repositories/chat_repository.dart';
import 'package:muhjaaa/repositories/doctor_repository.dart';
import 'package:muhjaaa/routes/app_routes.dart';
import 'package:muhjaaa/utils/app_colors.dart';
import 'package:muhjaaa/widgets/active_doctor_avatar.dart';
import 'package:muhjaaa/widgets/chat_list_item.dart';
import 'package:muhjaaa/widgets/custom_app_bar.dart';
import 'package:muhjaaa/widgets/search_field.dart';

class ChatListScreen extends StatelessWidget {
  const ChatListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ChatListCubit(
        context.read<ChatRepository>(),
        context.read<DoctorRepository>(),
      )..loadChatListData(),
      child: Scaffold(
        appBar: const CustomAppBar(title: 'المحادثات'),
        body: RefreshIndicator(
          onRefresh: () => context.read<ChatListCubit>().loadChatListData(),
          child: BlocBuilder<ChatListCubit, ChatListState>(
            builder: (context, state) {
              if (state is ChatListLoading || state is ChatListInitial) {
                return const Center(child: CircularProgressIndicator());
              }
              if (state is ChatListFailure) {
                return Center(
                  child: Text(
                    state.message,
                    textAlign: TextAlign.center,
                  ),
                );
              }
              if (state is ChatListLoaded) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Padding(
                      padding: EdgeInsets.fromLTRB(24, 8, 24, 16),
                      child: SearchField(hintText: 'البحث عن محادثة...'),
                    ),
                    const Padding(
                      padding:
                          EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                      child: Text(
                        'نشط الآن',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    if (state.activeDoctors.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 20.0),
                        child: Center(
                          child: Text(
                            'لا يوجد أطباء متصلين حالياً',
                            style: TextStyle(color: AppColors.lightGrey),
                          ),
                        ),
                      )
                    else
                      SizedBox(
                        height: 90,
                        child: ListView.builder(
                          shrinkWrap: true,
                          scrollDirection: Axis.horizontal,
                          reverse: true, // To start from the right
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          itemCount: state.activeDoctors.length,
                          itemBuilder: (context, index) {
                            final doctor = state.activeDoctors[index];
                            return ActiveDoctorAvatar(
                              imageUrl: doctor.imageUrl,
                              name: doctor.name.split(' ').first,
                            );
                          },
                        ),
                      ),
                    const Divider(indent: 24, endIndent: 24, height: 32),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 24.0),
                      child: Text(
                        'الرسائل',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (state.chatPreviews.isEmpty)
                      const Expanded(
                        child: Center(
                          child: Text(
                            'لا يوجد لديك محادثات سابقة',
                            style: TextStyle(color: AppColors.lightGrey),
                          ),
                        ),
                      )
                    else
                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 24.0),
                          itemCount: state.chatPreviews.length,
                          itemBuilder: (context, index) {
                            final preview = state.chatPreviews[index];
                            return ChatListItem(
                              preview: preview,
                              onTap: () {
                                Navigator.pushNamed(
                                  context,
                                  AppRoutes.conversation,
                                  arguments: {
                                    // ✅ --- THE FIX IS HERE --- ✅
                                    // We are now passing the sessionId along with the other data.
                                    'sessionId': preview.sessionId,
                                    'contactName': preview.doctorName,
                                    'contactImageUrl':
                                        preview.doctorImageUrl ?? '',
                                  },
                                );
                              },
                            );
                          },
                        ),
                      ),
                  ],
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
  }
}
