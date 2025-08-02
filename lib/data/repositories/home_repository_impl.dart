import 'package:muhjaaa/models/content_models.dart';
import 'package:muhjaaa/models/interactive_game_model.dart';
import 'package:muhjaaa/models/product_model.dart';
import 'package:muhjaaa/repositories/content_repository.dart';
import 'package:muhjaaa/repositories/failure.dart';
import 'package:muhjaaa/repositories/home_repository.dart';
import 'package:muhjaaa/utils/either.dart';

class HomeRepositoryImpl implements HomeRepository {
  final ContentRepository _contentRepository;

  HomeRepositoryImpl({required ContentRepository contentRepository})
      : _contentRepository = contentRepository;

  @override
  Future<Either<Failure, List<ArticleContent>>> getHomeArticles() {
    return _contentRepository.getArticles();
  }

  @override
  Future<Either<Failure, List<CardContent>>> getHomeCards() {
    return _contentRepository.getCards();
  }

  @override
  Future<Either<Failure, List<VideoContent>>> getHomeVideos() {
    return _contentRepository.getVideos();
  }

  @override
  Future<Either<Failure, CardContent>> getTipOfTheDay() async {
    await Future.delayed(const Duration(milliseconds: 100));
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
  Future<Either<Failure, List<InteractiveGameModel>>>
      getInteractiveGames() async {
    return const Right([]);
  }

  @override
  Future<Either<Failure, Product>> getRecommendedProduct() async {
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
}
