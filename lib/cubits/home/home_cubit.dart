// lib/cubits/home/home_cubit.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:muhjaaa/cubits/auth/auth_cubit.dart';
import 'package:muhjaaa/cubits/children/children_cubit.dart';
import 'package:muhjaaa/cubits/home/home_state.dart';
import 'package:muhjaaa/models/baby_info_model.dart';
import 'package:muhjaaa/models/content_models.dart';
import 'package:muhjaaa/repositories/failure.dart';
import 'package:muhjaaa/repositories/home_repository.dart';
import 'package:muhjaaa/utils/either.dart';

class HomeCubit extends Cubit<HomeState> {
  final HomeRepository _homeRepository;
  final AuthCubit _authCubit;
  final ChildrenCubit _childrenCubit;

  HomeCubit({
    required HomeRepository homeRepository,
    required AuthCubit authCubit,
    required ChildrenCubit childrenCubit,
  })  : _homeRepository = homeRepository,
        _authCubit = authCubit,
        _childrenCubit = childrenCubit,
        super(HomeInitial());

  Future<void> loadHomeData() async {
    emit(HomeLoading());

    final authState = _authCubit.state;
    if (authState is! Authenticated) {
      if (isClosed) return;
      emit(const HomeFailure('Authentication error: User not available.'));
      return;
    }

    final user = authState.user;
    final childrenState = _childrenCubit.state;
    BabyInfoModel? activeChild;
    if (childrenState is ChildrenLoaded && childrenState.children.isNotEmpty) {
      activeChild = childrenState.children.first;
    }

    final results = await Future.wait([
      _homeRepository.getTipOfTheDay(),
      _homeRepository.getHomeVideos(),
      _homeRepository.getHomeCards(),
      _homeRepository.getHomeArticles(),
    ]);

    if (isClosed) return;

    // ✅ THE FIX: Explicitly cast each result back to its correct type.
    final tipResult = results[0] as Either<Failure, CardContent>;
    final videosResult = results[1] as Either<Failure, List<VideoContent>>;
    final cardsResult = results[2] as Either<Failure, List<CardContent>>;
    final articlesResult = results[3] as Either<Failure, List<ArticleContent>>;

    if (tipResult.isLeft ||
        videosResult.isLeft ||
        cardsResult.isLeft ||
        articlesResult.isLeft) {
      emit(const HomeFailure('Failed to load some home screen data.'));
      return;
    }

    emit(
      HomeSuccess(
        user: user,
        activeChild: activeChild,
        tipOfTheDay: tipResult.rightValue,
        homeVideos: videosResult.rightValue,
        homeCards: cardsResult.rightValue,
        homeArticles: articlesResult.rightValue,
      ),
    );
  }
}
