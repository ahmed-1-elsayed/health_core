import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:health_care_app/feature/Screens/chat/data/repository/meal_repository.dart';
import 'package:health_care_app/models/home_model.dart';

import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  final MealRepository _repository = MealRepository.instance;

  StreamSubscription? _subscription;

  HomeCubit() : super(const HomeState()) {
    _loadHome();

    _subscription = _repository.mealsStream.listen((_) {
      _loadHome();
    });
  }

  void _loadHome() {
    emit(
      state.copyWith(
        data: HomeData(
          calories: _repository.totalCalories,
          protein: _repository.totalProtein,
          carbs: _repository.totalCarbs,
          fat: _repository.totalFat,
        ),
      ),
    );
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
