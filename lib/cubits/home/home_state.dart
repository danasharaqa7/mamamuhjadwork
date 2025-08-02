import 'package:equatable/equatable.dart';
import 'package:muhjaaa/models/baby_info_model.dart';
import 'package:muhjaaa/models/content_models.dart';
import 'package:muhjaaa/models/user_model.dart';

abstract class HomeState extends Equatable {
  const HomeState();
  @override
  List<Object?> get props => [];
}

class HomeInitial extends HomeState {}

class HomeLoading extends HomeState {}

class HomeSuccess extends HomeState {
  final UserModel user;
  final BabyInfoModel? activeChild;
  final CardContent tipOfTheDay;

  // ✅ MODIFIED TO HOLD LISTS OF CONTENT
  final List<VideoContent> homeVideos;
  final List<CardContent> homeCards;
  final List<ArticleContent> homeArticles;

  const HomeSuccess({
    required this.user,
    this.activeChild,
    required this.tipOfTheDay,
    required this.homeVideos,
    required this.homeCards,
    required this.homeArticles,
  });

  @override
  List<Object?> get props => [
        user,
        activeChild,
        tipOfTheDay,
        homeVideos,
        homeCards,
        homeArticles,
      ];
}

class HomeFailure extends HomeState {
  final String message;
  const HomeFailure(this.message);
  @override
  List<Object> get props => [message];
}
