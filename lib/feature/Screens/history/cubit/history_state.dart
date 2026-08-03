import 'package:equatable/equatable.dart';
import 'package:health_care_app/feature/Screens/chat/data/repository/meal_repository.dart';

class HistoryState extends Equatable {
  final List<SavedMeal> meals;

  const HistoryState({this.meals = const []});

  HistoryState copyWith({List<SavedMeal>? meals}) {
    return HistoryState(meals: meals ?? this.meals);
  }

  @override
  List<Object> get props => [meals];
}
