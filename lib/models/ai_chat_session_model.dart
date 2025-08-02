// lib/models/ai_chat_session_model.dart

import 'package:equatable/equatable.dart';

class AiChatSession extends Equatable {
  final int id;
  final String title;
  final String? summary;
  final DateTime createdAt;

  const AiChatSession({
    required this.id,
    required this.title,
    this.summary,
    required this.createdAt,
  });

  // ✅ --- تم تطبيق الإصلاح النهائي هنا --- ✅
  factory AiChatSession.fromJson(Map<String, dynamic> json) {
    // This logic now robustly handles both 'id' (from the list view)
    // and 'session_id' (from the create view).
    final dynamic idValue = json['id'] ?? json['session_id'];

    return AiChatSession(
      id: idValue as int,
      title: json['title'] as String,
      summary: json['summary'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  @override
  List<Object?> get props => [id, title, summary, createdAt];
}
