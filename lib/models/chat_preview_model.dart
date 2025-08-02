// lib/models/chat_preview_model.dart

import 'package:equatable/equatable.dart';
import 'package:intl/intl.dart';

class ChatPreview extends Equatable {
  final int sessionId;
  final int doctorId;
  final String doctorName;
  final String? doctorImageUrl;
  final String? doctorSpecialty;
  final bool isActive;
  final DateTime lastMessageTime;
  final int unreadCount;

  const ChatPreview({
    required this.sessionId,
    required this.doctorId,
    required this.doctorName,
    this.doctorImageUrl,
    this.doctorSpecialty,
    required this.isActive,
    required this.lastMessageTime,
    required this.unreadCount,
  });

  factory ChatPreview.fromJson(Map<String, dynamic> json) {
    final doctor = json['doctor'] as Map<String, dynamic>? ?? {};
    return ChatPreview(
      sessionId: json['id'] as int,
      doctorId: doctor['id'] as int? ?? 0,
      doctorName: doctor['full_name'] as String? ?? 'Unnamed Doctor',
      // These will be null from this API, which is expected.
      doctorImageUrl: doctor['image_url'] as String?,
      doctorSpecialty: doctor['specialty'] as String?,
      isActive: json['is_active'] as bool? ?? false,
      lastMessageTime: DateTime.parse(json['last_message_time'] as String),
      unreadCount: json['unread_count'] as int? ?? 0,
    );
  }

  String get formattedLastMessageTime {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final messageDay = DateTime(
        lastMessageTime.year, lastMessageTime.month, lastMessageTime.day);

    if (today == messageDay) {
      return DateFormat.jm('ar').format(lastMessageTime);
    } else {
      return DateFormat('yyyy/MM/dd', 'ar').format(lastMessageTime);
    }
  }

  // ✅ --- THIS METHOD IS NEW --- ✅
  // It allows us to create a new instance with updated fields.
  ChatPreview copyWith({
    String? doctorImageUrl,
    String? doctorSpecialty,
  }) {
    return ChatPreview(
      sessionId: sessionId,
      doctorId: doctorId,
      doctorName: doctorName,
      doctorImageUrl: doctorImageUrl ?? this.doctorImageUrl,
      doctorSpecialty: doctorSpecialty ?? this.doctorSpecialty,
      isActive: isActive,
      lastMessageTime: lastMessageTime,
      unreadCount: unreadCount,
    );
  }

  @override
  List<Object?> get props => [
        sessionId,
        doctorId,
        doctorName,
        doctorImageUrl,
        doctorSpecialty,
        isActive,
        lastMessageTime,
        unreadCount,
      ];
}
