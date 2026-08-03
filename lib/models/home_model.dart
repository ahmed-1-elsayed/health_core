import 'package:equatable/equatable.dart';

class HomeData extends Equatable {
  final int calories;
  final int protein;
  final int carbs;
  final int fat;

  final int targetCalories;
  final int targetProtein;
  final int targetCarbs;
  final int targetFat;

  const HomeData({
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    this.targetCalories = 2000,
    this.targetProtein = 120,
    this.targetCarbs = 250,
    this.targetFat = 65,
  });

  int get remainingCalories =>
      (targetCalories - calories).clamp(0, targetCalories);

  double get caloriesProgress => (calories / targetCalories).clamp(0.0, 1.0);

  double get proteinProgress => (protein / targetProtein).clamp(0.0, 1.0);

  double get carbsProgress => (carbs / targetCarbs).clamp(0.0, 1.0);

  double get fatProgress => (fat / targetFat).clamp(0.0, 1.0);

  @override
  List<Object> get props => [
    calories,
    protein,
    carbs,
    fat,
    targetCalories,
    targetProtein,
    targetCarbs,
    targetFat,
  ];
}
