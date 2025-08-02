import 'package:muhjaaa/models/content_models.dart';
import 'package:muhjaaa/repositories/failure.dart';
import 'package:muhjaaa/utils/either.dart';

abstract class ContentRepository {
  Future<Either<Failure, List<VideoContent>>> getVideos();
  Future<Either<Failure, List<CardContent>>> getCards();
  Future<Either<Failure, List<ArticleContent>>> getArticles();
  Future<Either<Failure, CardContent>> getCardDetails(String cardId);

  Future<Either<Failure, ArticleContent>> getArticleDetails(String articleId);
}
