import 'package:flutter_test/flutter_test.dart';
import 'package:health_care_app/feature/Screens/chat/data/repository/meal_repository.dart';
import 'package:health_care_app/models/meal_analysis.dart';

void main() {
  test('saved meal and analysis survive a JSON round trip', () {
    const meal = MealAnalysis(
      name: 'Lentil bowl',
      summary: 'A balanced lunch',
      calories: 420,
      protein: 24,
      carbs: 58,
      fat: 9,
      healthScore: 8,
    );
    final original = SavedMeal(
      id: 'stable-meal-id',
      meal: meal,
      imagePath: '/meals/lentil.jpg',
      date: DateTime(2026, 12, 27, 12),
    );
    final restored = SavedMeal.fromJson(original.toJson());
    expect(restored.id, original.id);
    expect(restored.meal, meal);
    expect(restored.imagePath, original.imagePath);
    expect(restored.date, original.date);
  });
}
