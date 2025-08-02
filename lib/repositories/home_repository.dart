import 'package:muhjaaa/models/content_models.dart';
import 'package:muhjaaa/models/interactive_game_model.dart';
import 'package:muhjaaa/models/product_model.dart';
import 'package:muhjaaa/repositories/failure.dart';
import 'package:muhjaaa/utils/either.dart';

abstract class HomeRepository {
  Future<Either<Failure, CardContent>> getTipOfTheDay();
  Future<Either<Failure, List<InteractiveGameModel>>> getInteractiveGames();

  // ✅ MODIFIED AND ADDED NEW METHODS
  Future<Either<Failure, List<ArticleContent>>> getHomeArticles();
  Future<Either<Failure, List<VideoContent>>> getHomeVideos();
  Future<Either<Failure, List<CardContent>>> getHomeCards();

  Future<Either<Failure, Product>> getRecommendedProduct();
}
