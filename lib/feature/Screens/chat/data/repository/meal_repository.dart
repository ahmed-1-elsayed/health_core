import 'dart:async';

import 'package:health_care_app/models/meal_analysis.dart';

class SavedMeal {
  final MealAnalysis meal;
  final String imagePath;
  final DateTime date;

  const SavedMeal({
    required this.meal,
    required this.imagePath,
    required this.date,
  });
}

class MealRepository {
  MealRepository._();

  static final MealRepository instance = MealRepository._();

  final List<SavedMeal> _meals = [];

  final StreamController<List<SavedMeal>> _controller =
      StreamController<List<SavedMeal>>.broadcast();

  Stream<List<SavedMeal>> get mealsStream => _controller.stream;

  List<SavedMeal> get meals => List.unmodifiable(_meals);

  void addMeal({
    required MealAnalysis meal,
    required String imagePath,
  }) {
    _meals.add(
      SavedMeal(
        meal: meal,
        imagePath: imagePath,
        date: DateTime.now(),
      ),
    );

    _controller.add(meals);
  }

  void clearMeals() {
    _meals.clear();
    _controller.add(meals);
  }

  int get totalCalories =>
      _meals.fold(0, (sum, e) => sum + e.meal.calories);

  int get totalProtein =>
      _meals.fold(0, (sum, e) => sum + e.meal.protein);

  int get totalCarbs =>
      _meals.fold(0, (sum, e) => sum + e.meal.carbs);

  int get totalFat =>
      _meals.fold(0, (sum, e) => sum + e.meal.fat);
}