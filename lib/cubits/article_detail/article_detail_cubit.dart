import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:muhjaaa/models/content_models.dart';
import 'package:muhjaaa/repositories/content_repository.dart';

part 'article_detail_state.dart';

class ArticleDetailCubit extends Cubit<ArticleDetailState> {
  final ContentRepository _contentRepository;

  ArticleDetailCubit(this._contentRepository) : super(ArticleDetailInitial());

  Future<void> fetchArticle(String articleId) async {
    emit(ArticleDetailLoading());
    final result = await _contentRepository.getArticleDetails(articleId);
    result.fold(
      (failure) => emit(ArticleDetailFailure(failure.message)),
      (article) => emit(ArticleDetailSuccess(article)),
    );
  }
}
