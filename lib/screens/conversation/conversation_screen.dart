// lib/screens/conversation/conversation_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:muhjaaa/cubits/conversation/conversation_cubit.dart';
import 'package:muhjaaa/screens/conversation/widgets/chat_input_bar.dart';
import 'package:muhjaaa/screens/conversation/widgets/message_bubble.dart';
import 'package:muhjaaa/screens/conversation/widgets/session_timer_chip.dart';
import 'package:muhjaaa/utils/app_colors.dart';
import 'package:muhjaaa/utils/helpers/date_time_formatter.dart';
import 'package:muhjaaa/widgets/time_ended_bottom_sheet.dart';

class ConversationScreen extends StatefulWidget {
  final String contactName;
  final String contactImageUrl;

  const ConversationScreen({
    super.key,
    required this.contactName,
    required this.contactImageUrl,
  });

  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // ✅ --- APPLYING THE DEFENSIVE FIX HERE AS WELL --- ✅
    final String cleanImageUrl = widget.contactImageUrl.trim();

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: AppColors.white,
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.darkGreyText),
            onPressed: () => Navigator.of(context).pop(),
          ),
          backgroundColor: AppColors.white,
          elevation: 1,
          shadowColor: AppColors.cardBorder,
          title: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    widget.contactName,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  Row(
                    children: [
                      Text(
                        'متصل الآن',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.onlineIndicator,
                            ),
                      ),
                      const SizedBox(width: 4),
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AppColors.onlineIndicator,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(width: 12),
              CircleAvatar(
                radius: 23,
                backgroundColor: AppColors.lightGrey20,
                backgroundImage: (cleanImageUrl.isNotEmpty)
                    ? NetworkImage(cleanImageUrl)
                    : null,
                child: (cleanImageUrl.isEmpty)
                    ? const Icon(Icons.person,
                        size: 20, color: AppColors.lightGrey)
                    : null,
              ),
              const SizedBox(width: 16),
            ],
          ),
          actions: [
            BlocBuilder<ConversationCubit, ConversationState>(
              builder: (context, state) {
                if (state.sessionTimer != null &&
                    state.sessionTimer! > Duration.zero) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: Center(
                      child: SessionTimerChip(
                        time: formatDuration(state.sessionTimer!),
                      ),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ],
          titleSpacing: 0,
        ),
        body: BlocListener<ConversationCubit, ConversationState>(
          listener: (context, state) {
            if (state.status == ConversationStatus.success) {
              _scrollToBottom();
            }
            if (state.isTimeUp) {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (context) => const TimeEndedBottomSheet(),
              );
            }
          },
          child: Column(
            children: [
              Expanded(
                child: BlocBuilder<ConversationCubit, ConversationState>(
                  builder: (context, state) {
                    if (state.status == ConversationStatus.loading) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (state.status == ConversationStatus.failure) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Text(state.error ?? 'حدث خطأ غير متوقع.'),
                        ),
                      );
                    }
                    return ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.all(8.0),
                      itemCount: state.messages.length,
                      itemBuilder: (context, index) {
                        return MessageBubble(
                          message: state.messages[index],
                          // Pass the clean URL to the message bubble too.
                          contactImageUrl: cleanImageUrl,
                        );
                      },
                    );
                  },
                ),
              ),
              ChatInputBar(
                onSend: (text) =>
                    context.read<ConversationCubit>().sendMessage(text),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
