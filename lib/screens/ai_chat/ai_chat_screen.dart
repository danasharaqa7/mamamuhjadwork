// lib/screens/ai_chat/ai_chat_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:muhjaaa/cubits/ai_chat/ai_chat_cubit.dart';
import 'package:muhjaaa/cubits/auth/auth_cubit.dart';
import 'package:muhjaaa/models/ai_chat_session_model.dart';
import 'package:muhjaaa/screens/conversation/widgets/chat_input_bar.dart';
import 'package:muhjaaa/screens/conversation/widgets/message_bubble.dart';
import 'package:muhjaaa/utils/app_colors.dart';
import 'package:muhjaaa/widgets/custom_app_bar.dart';

class AiChatScreen extends StatelessWidget {
  // ✅ --- أصبح يستقبل كائن الجلسة --- ✅
  final AiChatSession? session;

  const AiChatScreen({super.key, this.session});

  @override
  Widget build(BuildContext context) {
    // The BlocProvider is now handled by the AppRouter.
    return const _AiChatView();
  }
}

class _AiChatView extends StatefulWidget {
  const _AiChatView();

  @override
  State<_AiChatView> createState() => _AiChatViewState();
}

class _AiChatViewState extends State<_AiChatView> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.read<AuthCubit>().state;
    String userUsername = 'user';
    if (authState is Authenticated) {
      userUsername = authState.user.username;
    }

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: CustomAppBar(
        title:
            context.watch<AiChatCubit>().state.sessionTitle ?? 'محادثة جديدة',
      ),
      body: BlocConsumer<AiChatCubit, AiChatState>(
        listener: (context, state) {
          if (state.messages.isNotEmpty) {
            _scrollToBottom();
          }
          if (state.status == AiChatStatus.failure && state.error != null) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(
                    'حدث خطأ: ${state.error}',
                    textAlign: TextAlign.right,
                  ),
                  backgroundColor: Colors.red,
                ),
              );
          }
        },
        builder: (context, state) {
          return Column(
            children: [
              Expanded(
                child:
                    (state.status == AiChatStatus.loading &&
                        state.messages.isEmpty)
                    ? const Center(child: CircularProgressIndicator())
                    : ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.all(8.0),
                        itemCount: state.messages.length,
                        itemBuilder: (context, index) {
                          final message = state.messages[index];
                          final imageUrl = message.senderUsername == 'ai_mama'
                              ? 'assets/images/ai_avatar.png'
                              : null;

                          return MessageBubble(
                            message: message,
                            contactImageUrl: imageUrl,
                          );
                        },
                      ),
              ),
              if (state.status == AiChatStatus.loading &&
                  state.messages.isNotEmpty)
                const Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primaryRed,
                      strokeWidth: 2,
                    ),
                  ),
                ),
              ChatInputBar(
                onSend: (message) {
                  context.read<AiChatCubit>().sendMessage(
                    message,
                    userUsername: userUsername,
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
