// lib/widgets/chat_list_item.dart

import 'package:flutter/material.dart';
import 'package:muhjaaa/models/chat_preview_model.dart';
import 'package:muhjaaa/utils/app_colors.dart';

class ChatListItem extends StatelessWidget {
  final ChatPreview preview;
  final VoidCallback onTap;

  const ChatListItem({super.key, required this.preview, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    // ✅ --- THE DEFINITIVE FIX IS HERE --- ✅
    // We create a clean, trimmed version of the URL right at the start.
    final String? cleanImageUrl = preview.doctorImageUrl?.trim();

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12.0),
        child: Row(
          children: [
            // Left part: Timestamp and unread count
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  preview.formattedLastMessageTime,
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.lightGrey,
                  ),
                ),
                const SizedBox(height: 8),
                if (preview.unreadCount > 0)
                  Container(
                    width: 24,
                    height: 24,
                    decoration: const BoxDecoration(
                      color: AppColors.primaryRed,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        preview.unreadCount.toString(),
                        style: textTheme.labelSmall?.copyWith(
                          color: AppColors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  )
                else
                  const SizedBox(width: 24, height: 24),
              ],
            ),
            const SizedBox(width: 12),
            // Middle part: Doctor name and specialty
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    preview.doctorName,
                    textAlign: TextAlign.right,
                    style: textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (preview.doctorSpecialty != null &&
                      preview.doctorSpecialty!.isNotEmpty)
                    Text(
                      preview.doctorSpecialty!,
                      textAlign: TextAlign.right,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.darkGreyText,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            // Right part: Avatar
            Stack(
              alignment: Alignment.topRight,
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: AppColors.lightGrey20,
                  // We use the new 'cleanImageUrl' here.
                  backgroundImage:
                      (cleanImageUrl != null && cleanImageUrl.isNotEmpty)
                          ? NetworkImage(cleanImageUrl)
                          : null,
                  child: (cleanImageUrl == null || cleanImageUrl.isEmpty)
                      ? const Icon(Icons.person,
                          size: 30, color: AppColors.lightGrey)
                      : null,
                ),
                if (preview.isActive)
                  Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: AppColors.onlineIndicator,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.white, width: 2),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
