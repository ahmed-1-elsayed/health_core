import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:health_care_app/feature/Screens/chat/data/repository/meal_repository.dart';
import 'history_state.dart';

class HistoryCubit extends Cubit<HistoryState> {
  final MealRepository _repository = MealRepository.instance;

  StreamSubscription? _subscription;

  HistoryCubit() : super(const HistoryState()) {
    emit(state.copyWith(meals: _repository.meals));

    _subscription = _repository.mealsStream.listen((meals) {
      emit(state.copyWith(meals: meals));
    });
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
