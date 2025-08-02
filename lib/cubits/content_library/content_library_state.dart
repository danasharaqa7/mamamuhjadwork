import 'package:equatable/equatable.dart';
import 'package:muhjaaa/models/content_models.dart';

// ✅ THIS IS WHERE ContentType IS DEFINED
enum ContentType { videos, cards, articles }

abstract class ContentLibraryState extends Equatable {
  const ContentLibraryState();
  @override
  List<Object> get props => [];
}

class ContentLibraryInitial extends ContentLibraryState {}

class ContentLibraryLoading extends ContentLibraryState {}

class ContentLibraryLoaded extends ContentLibraryState {
  final ContentType selectedTab;
  final List<ContentItem> items;

  const ContentLibraryLoaded({required this.selectedTab, required this.items});

  @override
  List<Object> get props => [selectedTab, items];
}

class ContentLibraryFailure extends ContentLibraryState {
  final String message;
  const ContentLibraryFailure(this.message);
  @override
  List<Object> get props => [message];
}

class ShowCardDetailSheet extends ContentLibraryLoaded {
  final CardContent cardDetails;
  const ShowCardDetailSheet({
    required this.cardDetails,
    required super.selectedTab,
    required super.items,
  });

  @override
  List<Object> get props => [cardDetails, selectedTab, items];
}
