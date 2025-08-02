import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:muhjaaa/models/experience_post_model.dart';
import 'package:muhjaaa/utils/app_colors.dart';

class ExperiencePostCard extends StatelessWidget {
  final ExperiencePostModel post;

  const ExperiencePostCard({super.key, required this.post});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              post.title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryRed,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              post.content,
              style: const TextStyle(
                fontSize: 15,
                color: AppColors.darkGreyText,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 16), // Increased spacing
            const Divider(height: 1), // Added a visual separator
            const SizedBox(height: 8),
            // ✅ --- THIS ENTIRE ROW IS NEW ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Status Chip
                Chip(
                  label: Text(
                    post.statusText, // Using the new getter
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  backgroundColor:
                      post.statusColor, // Using the new color getter
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  visualDensity: VisualDensity.compact,
                ),
                // Date Text
                Text(
                  'تاريخ النشر: ${DateFormat('yyyy-MM-dd').format(post.createdAt)}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.lightGrey,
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
