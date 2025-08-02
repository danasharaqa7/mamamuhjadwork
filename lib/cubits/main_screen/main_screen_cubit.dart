import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:muhjaaa/cubits/main_screen/main_screen_state.dart';

class MainScreenCubit extends Cubit<MainScreenState> {
  MainScreenCubit() : super(const MainScreenState());

  void changeTab(int index) {
    emit(MainScreenState(tabIndex: index));
  }
}
