// lib/models/message_model.dart

import 'package:equatable/equatable.dart';

class Message extends Equatable {
  final String senderUsername;
  final String message;
  final String timestamp;
  final bool isRead;

  const Message({
    required this.senderUsername,
    required this.message,
    required this.timestamp,
    this.isRead = false,
  });

  // ✅ --- THIS IS THE DEFINITIVE FIX FOR THE EMPTY BUBBLES ---
  factory Message.fromJson(Map<String, dynamic> json) {
    final sender = json['sender'] as String? ?? 'user';

    // It now checks for 'reply', 'content', OR 'message' to get the text.
    final messageContent =
        (json['reply'] ?? json['content'] ?? json['message']) as String? ?? '';

    return Message(
      senderUsername: sender == 'assistant' ? 'ai_mama' : sender,
      message: messageContent,
      timestamp:
          json['timestamp'] as String? ?? DateTime.now().toIso8601String(),
      isRead: json['is_read'] as bool? ?? false,
    );
  }

  @override
  List<Object?> get props => [senderUsername, message, timestamp, isRead];
}
