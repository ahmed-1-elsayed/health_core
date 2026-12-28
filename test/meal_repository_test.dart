import 'package:flutter_test/flutter_test.dart';
import 'package:health_care_app/feature/Screens/chat/data/repository/meal_repository.dart';
import 'package:health_care_app/models/meal_analysis.dart';

MealAnalysis _makeMeal({
  required String name,
  required int calories,
  required int protein,
  required int carbs,
  required int fat,
}) {
  return MealAnalysis(
    name: name,
    summary: '$name summary',
    calories: calories,
    protein: protein,
    carbs: carbs,
    fat: fat,
    healthScore: 8,
  );
}

void main() {
  group('MealRepository', () {
    test(
      'todayMeals and totals include only meals from the current local day',
      () {
        var now = DateTime(2026, 12, 25, 10, 0);
        final repo = MealRepository.forTesting(
          clock: () => now,
          userIdProvider: () => 'user-a',
        );
        addTearDown(repo.dispose);

        // Yesterday's meal
        repo.addMeal(
          meal: _makeMeal(
            name: 'Yesterday Pasta',
            calories: 600,
            protein: 20,
            carbs: 80,
            fat: 15,
          ),
          imagePath: '/tmp/yesterday.jpg',
        );

        // Advance clock to today
        now = DateTime(2026, 12, 26, 9, 0);
        repo.addMeal(
          meal: _makeMeal(
            name: 'Breakfast Eggs',
            calories: 300,
            protein: 24,
            carbs: 4,
            fat: 20,
          ),
          imagePath: '/tmp/breakfast.jpg',
        );

        now = DateTime(2026, 12, 26, 13, 30);
        repo.addMeal(
          meal: _makeMeal(
            name: 'Lunch Chicken',
            calories: 500,
            protein: 45,
            carbs: 30,
            fat: 12,
          ),
          imagePath: '/tmp/lunch.jpg',
        );

        expect(repo.meals.length, 3);
        expect(repo.todayMeals.length, 2);
        expect(repo.totalCalories, 800);
        expect(repo.totalProtein, 69);
        expect(repo.totalCarbs, 34);
        expect(repo.totalFat, 32);
      },
    );

    test('isolates meals and totals per signed-in user', () {
      String? currentUser = 'user-1';
      final now = DateTime(2026, 12, 26, 12, 0);
      final repo = MealRepository.forTesting(
        clock: () => now,
        userIdProvider: () => currentUser,
      );
      addTearDown(repo.dispose);

      repo.addMeal(
        meal: _makeMeal(
          name: 'User 1 Salad',
          calories: 250,
          protein: 15,
          carbs: 20,
          fat: 10,
        ),
        imagePath: '/tmp/u1.jpg',
      );

      currentUser = 'user-2';
      expect(repo.meals, isEmpty);
      expect(repo.totalCalories, 0);

      repo.addMeal(
        meal: _makeMeal(
          name: 'User 2 Burger',
          calories: 700,
          protein: 35,
          carbs: 50,
          fat: 35,
        ),
        imagePath: '/tmp/u2.jpg',
      );

      expect(repo.meals.length, 1);
      expect(repo.totalCalories, 700);

      // Signed out user sees no meals and cannot add
      currentUser = null;
      expect(repo.meals, isEmpty);
      repo.addMeal(
        meal: _makeMeal(
          name: 'Anonymous Meal',
          calories: 100,
          protein: 5,
          carbs: 10,
          fat: 2,
        ),
        imagePath: '/tmp/anon.jpg',
      );

      // Switching back to user-1 shows only user-1's meal
      currentUser = 'user-1';
      expect(repo.meals.length, 1);
      expect(repo.meals.first.meal.name, 'User 1 Salad');
      expect(repo.totalCalories, 250);

      // Clearing user-1 does not affect user-2
      repo.clearMeals();
      expect(repo.meals, isEmpty);

      currentUser = 'user-2';
      expect(repo.meals.length, 1);
      expect(repo.totalCalories, 700);
    });
  });
}
