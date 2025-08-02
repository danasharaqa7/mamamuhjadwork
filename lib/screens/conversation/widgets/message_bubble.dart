// lib/screens/conversation/widgets/message_bubble.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:muhjaaa/cubits/auth/auth_cubit.dart';
import 'package:muhjaaa/models/message_model.dart';
import 'package:muhjaaa/utils/app_colors.dart';

class MessageBubble extends StatelessWidget {
  final Message message;
  final String? contactImageUrl;

  const MessageBubble({super.key, required this.message, this.contactImageUrl});

  // ✅ --- THIS HELPER WIDGET IS THE FIX FOR THE IMAGE CRASH ---
  // It checks if the URL is a local asset or a network image.
  ImageProvider _getImageProvider(String url) {
    if (url.startsWith('assets/')) {
      return AssetImage(url); // Use AssetImage for local assets
    } else {
      return NetworkImage(url); // Use NetworkImage for http URLs
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.read<AuthCubit>().state;
    bool isUser = false;
    if (authState is Authenticated) {
      isUser = message.senderUsername == authState.user.username;
    }

    if (message.senderUsername != 'ai_mama' && authState is! Authenticated) {
      isUser = true;
    }

    final alignment = isUser ? Alignment.centerRight : Alignment.centerLeft;
    final color = isUser ? AppColors.primaryRed : AppColors.userMessageBg;
    final textColor = isUser ? AppColors.white : AppColors.darkGreyText;

    final borderRadius = isUser
        ? const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
            bottomLeft: Radius.circular(20),
            bottomRight: Radius.circular(4),
          )
        : const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
            bottomLeft: Radius.circular(4),
            bottomRight: Radius.circular(20),
          );

    final bubble = Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      decoration: BoxDecoration(color: color, borderRadius: borderRadius),
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width * 0.75,
      ),
      child: Text(
        message.message,
        style: TextStyle(
          color: textColor,
          fontFamily: 'Cairo',
          fontSize: 15,
          height: 1.5,
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment:
            isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!isUser && contactImageUrl != null)
            Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: CircleAvatar(
                radius: 16,
                // ✅ Now using our safe helper method
                backgroundImage: _getImageProvider(contactImageUrl!),
              ),
            ),
          Flexible(child: bubble),
        ],
      ),
    );
  }
}
