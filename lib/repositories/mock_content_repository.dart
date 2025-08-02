import 'package:flutter/material.dart';
import 'package:muhjaaa/models/content_models.dart';
import 'package:muhjaaa/repositories/content_repository.dart';
import 'package:muhjaaa/repositories/failure.dart';
import 'package:muhjaaa/utils/app_colors.dart';
import 'package:muhjaaa/utils/either.dart';

class MockContentRepository implements ContentRepository {
  final List<ArticleContent> _mockArticles = List.generate(
    6,
    (index) => ArticleContent(
      id: 'art_$index',
      isFavorited: index.isEven,
      title: 'اهمية الاعتناء بالطفل',
      snippet:
          'هنا يتم كتابة جزء من المقال بشكل بسيط وواضح لجذب انتباه المستخدم للقراءة...',
      author: 'مسلم بواية',
      date: '27/12/2025',
      // ✨ الإصلاح: التأكد من تطابق اسم الحقل
      imageUrl: 'https://picsum.photos/seed/$index/100/100',
      cardColor: [
        AppColors.primaryOrange,
        AppColors.primaryRed,
        const Color(0xFF69C0C4),
      ][index % 3],
    ),
  );

  final List<CardContent> _mockCards = List.generate(
    12,
    (index) => CardContent(
      id: 'card_$index',
      isFavorited: index.isOdd,
      title: 'نصيحة سريعة للأم الجديدة',
      // ✨ الإصلاح: استخدام الحقول الجديدة
      coverImage: 'https://picsum.photos/seed/${index + 50}/300/400',
      detailImage: 'https://picsum.photos/seed/${index + 60}/600/800',
    ),
  );

  @override
  Future<Either<Failure, List<ArticleContent>>> getArticles() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return Right(_mockArticles);
  }

  @override
  Future<Either<Failure, List<CardContent>>> getCards() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return Right(_mockCards);
  }

  @override
  Future<Either<Failure, CardContent>> getCardDetails(String cardId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final card = _mockCards.firstWhere(
      (c) => c.id == cardId,
      orElse: () => const CardContent(
        id: 'not_found',
        isFavorited: false,
        title: 'Card Not Found',
        // ✨ الإصلاح: استخدام الحقول الجديدة
        coverImage: '',
        detailImage: '',
      ),
    );
    if (card.id == 'not_found') {
      return const Left(Failure('Card not found'));
    }
    return Right(card);
  }

  @override
  Future<Either<Failure, List<VideoContent>>> getVideos() async {
    await Future.delayed(const Duration(milliseconds: 500));
    final mockVideos = List.generate(
      8,
      (index) => VideoContent(
        id: 'vid_$index',
        isFavorited: index.isEven,
        title: 'Lorem ipsum dolor sit amet',
        source: 'Invision',
        videoUrl: 'https://www.youtube.com/watch?v=dQw4w9WgXcQ',
      ),
    );
    return Right(mockVideos);
  }

  @override
  Future<Either<Failure, ArticleContent>> getArticleDetails(String articleId) {
    // TODO: implement getArticleDetails
    throw UnimplementedError();
  }
}
