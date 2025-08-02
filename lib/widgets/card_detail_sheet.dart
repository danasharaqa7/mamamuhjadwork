import 'package:flutter/material.dart';
import 'package:muhjaaa/models/content_models.dart';
import 'package:muhjaaa/utils/app_colors.dart';

class CardDetailSheet extends StatelessWidget {
  final CardContent card;

  const CardDetailSheet({super.key, required this.card});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(25.0),
          topRight: Radius.circular(25.0),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(
            width: 40,
            height: 5,
            margin: const EdgeInsets.only(bottom: 16.0),
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          // Card Image with Favorite Icon
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16.0),
                // ✨ التعديل: استخدام الصورة المخصصة للتفاصيل
                child: Image.network(
                  card.detailImageUrl,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => Container(
                    height: 200, // Example height on error
                    color: AppColors.lightGrey20,
                    child: const Icon(
                      Icons.image_not_supported_outlined,
                      color: AppColors.lightGrey,
                      size: 50,
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.white.withOpacity(0.7),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: Icon(
                      card.isFavorited ? Icons.favorite : Icons.favorite_border,
                      color: AppColors.primaryRed,
                    ),
                    onPressed: () {
                      // Logic is handled in the grid item, this is for display
                    },
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Title
          Text(
            card.title,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          // Description
          if (card.description != null && card.description!.isNotEmpty)
            Text(
              card.description!,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.darkGreyText,
                    height: 1.5,
                  ),
            ),
          const SizedBox(height: 24),
          // Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('تم'),
            ),
          ),
        ],
      ),
    );
  }
}
