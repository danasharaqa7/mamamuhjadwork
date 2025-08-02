// lib/models/experience_post_model.dart

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:muhjaaa/utils/app_colors.dart';

// ✅ --- ADDED AN ENUM FOR TYPE-SAFETY ---
// This represents the possible states from the API.
enum ExperienceStatus {
  approved,
  pending,
  declined,
  unknown, // Fallback for safety
}

class ExperiencePostModel extends Equatable {
  final int id;
  final int userId;
  final String title;
  final String content;
  // ✅ --- REPLACED 'isApproved' WITH THE NEW ENUM ---
  final ExperienceStatus status;
  final DateTime createdAt;

  const ExperiencePostModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.content,
    required this.status, // Updated constructor
    required this.createdAt,
  });

  // ✅ --- UPDATED THE STATUS TEXT GETTER ---
  String get statusText {
    switch (status) {
      case ExperienceStatus.approved:
        return 'تمت الموافقة';
      case ExperienceStatus.pending:
        return 'قيد المراجعة';
      case ExperienceStatus.declined:
        return 'مرفوض';
      default:
        return 'غير معروف';
    }
  }

  // ✅ --- UPDATED THE STATUS COLOR GETTER ---
  Color get statusColor {
    switch (status) {
      case ExperienceStatus.approved:
        return AppColors.positiveGreen;
      case ExperienceStatus.pending:
        return Colors.orange.shade700;
      case ExperienceStatus.declined:
        return AppColors.primaryRed;
      default:
        return AppColors.lightGrey;
    }
  }

  // ✅ --- UPDATED THE FROMJSON FACTORY ---
  factory ExperiencePostModel.fromJson(Map<String, dynamic> json) {
    // This logic safely handles the status string from the API.
    String statusString = (json['status'] as String? ?? '').toUpperCase();
    ExperienceStatus status;
    switch (statusString) {
      case 'APPROVED':
        status = ExperienceStatus.approved;
        break;
      case 'PENDING':
        status = ExperienceStatus.pending;
        break;
      case 'DECLINED':
        status = ExperienceStatus.declined;
        break;
      default:
        // Fallback for old data or unexpected values.
        // It checks the old 'is_approved' field if 'status' is missing.
        status = (json['is_approved'] as bool? ?? false)
            ? ExperienceStatus.approved
            : ExperienceStatus.pending;
    }

    return ExperiencePostModel(
      id: json['id'] as int,
      userId: json['user'] as int,
      title: json['title'] as String,
      content: json['content'] as String,
      status: status, // Use the new parsed status
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        title,
        content,
        status, // Use status in props
        createdAt,
      ];
}
