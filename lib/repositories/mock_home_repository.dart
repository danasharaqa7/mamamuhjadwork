import 'package:muhjaaa/models/content_models.dart';
import 'package:muhjaaa/models/interactive_game_model.dart';
import 'package:muhjaaa/models/product_model.dart';
import 'package:muhjaaa/repositories/failure.dart';
import 'package:muhjaaa/repositories/home_repository.dart';
import 'package:muhjaaa/utils/app_colors.dart';
import 'package:muhjaaa/utils/either.dart';

class MockHomeRepository implements HomeRepository {
  @override
  Future<Either<Failure, List<InteractiveGameModel>>>
      getInteractiveGames() async {
    await Future.delayed(const Duration(milliseconds: 300));
    final games = [
      const InteractiveGameModel(
        id: 'game1',
        title: 'لعبة فرز الألوان',
        assetPath: 'https://picsum.photos/seed/game1/200/300',
      ),
    ];
    return Right(games);
  }

  @override
  Future<Either<Failure, Product>> getRecommendedProduct() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return const Right(
      Product(
        id: 'p1',
        name: 'S26 Gold',
        imageUrl: 'assets/images/s26.png',
        price: 12.00,
        categoryId: 'cat_milk',
      ),
    );
  }

  @override
  Future<Either<Failure, CardContent>> getTipOfTheDay() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return const Right(
      CardContent(
        id: 'tip1',
        isFavorited: false,
        title: 'نصيحة اليوم من ماما مهجة',
        // ✨ الإصلاح: استخدام الحقول الجديدة
        coverImage: 'assets/images/AddBaby.png',
        detailImage: 'assets/images/AddBaby.png',
        description:
            'احرصي على التحدث مع طفلك الرضيع، فهذا يساعد على تطور مهاراته اللغوية.',
      ),
    );
  }

  @override
  Future<Either<Failure, List<ArticleContent>>> getHomeArticles() async {
    await Future.delayed(const Duration(milliseconds: 400));
    final articles = [
      const ArticleContent(
        id: 'course1',
        isFavorited: false,
        title: 'كيف أتفاعل مع طفلي',
        snippet: 'طرق عملية لتعزيز الرابط بينك وبين طفلك.',
        author: 'فريق مهجة',
        date: '2025-07-03',
        // ✨ الإصلاح: التأكد من تطابق اسم الحقل
        imageUrl: 'https://picsum.photos/seed/course1/400/200',
        cardColor: AppColors.lightPink,
      ),
    ];
    return Right(articles);
  }

  @override
  Future<Either<Failure, List<CardContent>>> getHomeCards() async {
    await Future.delayed(const Duration(milliseconds: 400));
    final cards = List.generate(
      5,
      (index) => CardContent(
        id: 'home_card_$index',
        isFavorited: index.isEven,
        title: 'بطاقة تفاعلية رقم ${index + 1}',
        // ✨ الإصلاح: استخدام الحقول الجديدة
        coverImage: 'https://picsum.photos/seed/hcard${index + 10}/300/400',
        detailImage: 'https://picsum.photos/seed/hcard${index + 10}/600/800',
        description: 'وصف مختصر للبطاقة التفاعلية',
      ),
    );
    return Right(cards);
  }

  @override
  Future<Either<Failure, List<VideoContent>>> getHomeVideos() async {
    await Future.delayed(const Duration(milliseconds: 400));
    final videos = List.generate(
      5,
      (index) => VideoContent(
        id: 'home_vid_$index',
        isFavorited: index.isOdd,
        title: 'فيديو تعليمي للأطفال رقم ${index + 1}',
        source: 'YouTube',
        videoUrl: 'https://www.youtube.com/watch?v=dQw4w9WgXcQ',
      ),
    );
    return Right(videos);
  }
}
