import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:muhjaaa/cubits/content_library/content_library_cubit.dart';
import 'package:muhjaaa/models/content_models.dart';
import 'package:muhjaaa/routes/app_routes.dart';
import 'package:muhjaaa/utils/app_colors.dart';

class ArticleListItem extends StatelessWidget {
  final ArticleContent article;

  const ArticleListItem({super.key, required this.article});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // التنقل إلى شاشة التفاصيل لعرض المقال الكامل
        Navigator.pushNamed(
          context,
          AppRoutes.articleDetail,
          arguments: article.id,
        );
      },
      child: Padding(
        padding: const EdgeInsets.only(bottom: 16.0),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16.0),
          child: Stack(
            alignment: Alignment.topLeft,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: article.cardColor),
                child: Row(
                  textDirection: TextDirection.rtl,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            article.title,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: AppColors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          // ✨ التعديل الجوهري: نستخدم الآن المقتطف 'snippet'
                          Text(
                            article.snippet,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.white,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Text(
                                article.author,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.white.withAlpha(200),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                article.date,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.white.withAlpha(200),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        article.imageUrl,
                        width: 90,
                        height: 90,
                        fit: BoxFit.cover,
                        errorBuilder: (c, e, s) => Container(
                          width: 90,
                          height: 90,
                          color: AppColors.white.withAlpha(50),
                          child: const Icon(
                            Icons.image_not_supported_outlined,
                            color: AppColors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                top: -30,
                right: -30,
                child: GestureDetector(
                  onTap: () {
                    context.read<ContentLibraryCubit>().toggleFavorite(
                          article.id,
                        );
                  },
                  child: Container(
                    color: Colors.transparent,
                    padding: const EdgeInsets.all(12.0),
                    child: SvgPicture.asset(
                      article.isFavorited
                          ? 'assets/icons/Nfev.svg'
                          : 'assets/icons/fev.svg',
                      width: 90,
                      height: 90,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
