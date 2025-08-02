import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:muhjaaa/cubits/article_detail/article_detail_cubit.dart';
import 'package:muhjaaa/repositories/content_repository.dart';
import 'package:muhjaaa/utils/app_colors.dart';

class ArticleDetailScreen extends StatelessWidget {
  final String articleId;

  const ArticleDetailScreen({super.key, required this.articleId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          ArticleDetailCubit(context.read<ContentRepository>())
            ..fetchArticle(articleId),
      child: Scaffold(
        appBar: AppBar(title: const Text('مكتبة الأنشطة التفاعلية')),
        body: BlocBuilder<ArticleDetailCubit, ArticleDetailState>(
          builder: (context, state) {
            if (state is ArticleDetailLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is ArticleDetailFailure) {
              return Center(child: Text(state.message));
            }
            if (state is ArticleDetailSuccess) {
              final article = state.article;
              return SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16.0),
                        child: Image.network(
                          article.imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(
                                height: 200,
                                color: AppColors.lightGrey20,
                                child: const Icon(
                                  Icons.image_not_supported_outlined,
                                  color: AppColors.lightGrey,
                                  size: 50,
                                ),
                              ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        article.title,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      if (article.content != null)
                        Text(
                          article.content!,
                          textAlign: TextAlign.right,
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(height: 1.7, fontSize: 16),
                        ),
                      const SizedBox(height: 24),
                      // You can add the author avatar here if needed
                    ],
                  ),
                ),
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
