import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:muhjaaa/cubits/content_library/content_library_cubit.dart';
import 'package:muhjaaa/models/content_models.dart';
import 'package:muhjaaa/utils/app_colors.dart';

class ColoredCardGridItem extends StatelessWidget {
  final CardContent card;

  const ColoredCardGridItem({super.key, required this.card});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // This remains correct, it fetches the full details for the sheet
        context.read<ContentLibraryCubit>().fetchAndShowCardDetails(card.id);
      },
      child: Card(
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.0),
        ),
        elevation: 3,
        shadowColor: Colors.black.withOpacity(0.2),
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            Positioned.fill(
              // ✨ التعديل: استخدام الصورة المخصصة للقائمة
              child: Image.network(
                card.listImageUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  color: AppColors.lightGrey20,
                  child: const Icon(
                    Icons.image_not_supported_outlined,
                    color: AppColors.lightGrey,
                    size: 40,
                  ),
                ),
              ),
            ),
            Positioned(
              top: 4,
              right: 4,
              child: IconButton(
                icon: Icon(
                  card.isFavorited ? Icons.favorite : Icons.favorite_border,
                  color: AppColors.white,
                  shadows: const [Shadow(blurRadius: 2, color: Colors.black54)],
                ),
                onPressed: () {
                  context.read<ContentLibraryCubit>().toggleFavorite(card.id);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
