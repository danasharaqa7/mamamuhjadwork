import 'package:equatable/equatable.dart';

class InteractiveGameModel extends Equatable {
  final String id;
  final String title;
  final String assetPath;

  const InteractiveGameModel({
    required this.id,
    required this.title,
    required this.assetPath,
  });

  @override
  List<Object?> get props => [id, title, assetPath];
}
