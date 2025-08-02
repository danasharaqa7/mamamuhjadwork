import 'package:equatable/equatable.dart';

class MainScreenState extends Equatable {
  final int tabIndex;

  const MainScreenState({this.tabIndex = 2}); // Default to Home tab

  @override
  List<Object> get props => [tabIndex];
}
