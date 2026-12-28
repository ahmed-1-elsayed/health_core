import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:health_care_app/feature/Screens/chat/data/repository/meal_repository.dart';
import 'history_state.dart';

class HistoryCubit extends Cubit<HistoryState> {
  HistoryCubit({MealRepository? repository})
    : _repository = repository ?? MealRepository.instance,
      super(const HistoryState()) {
    emit(state.copyWith(meals: _repository.meals));
    _subscription = _repository.mealsStream.listen((meals) {
      if (!isClosed) emit(state.copyWith(meals: meals));
    });
  }

  final MealRepository _repository;
  StreamSubscription? _subscription;

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    await super.close();
  }
}
