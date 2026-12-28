import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:health_care_app/feature/Screens/chat/data/repository/meal_repository.dart';
import 'package:health_care_app/feature/Screens/home/cubit/home_state.dart';
import 'package:health_care_app/feature/Screens/home/cubit/tracking_cubit.dart';
import 'package:health_care_app/models/meal_analysis.dart';
import 'package:health_care_app/models/nutrition_plan.dart';

void main() {
  test(
    'clears tracking and loads the new account when auth user changes',
    () async {
      final values = <String, String>{
        'water_user-a_${_today()}': '4',
        'water_goal_user-a_${_today()}': '9',
        'water_user-b_${_today()}': '2',
        'water_goal_user-b_${_today()}': '7',
      };
      String? currentUser = 'user-a';
      final authChanges = StreamController<String?>.broadcast();
      final meals = MealRepository.forTesting(
        userIdProvider: () => currentUser,
      );
      final cubit = TrackingCubit(
        userIdProvider: () => currentUser,
        userIdChanges: authChanges.stream,
        readValue: (key) async => values[key],
        writeValue: (key, value) async => values[key] = value,
        mealRepository: meals,
      );
      addTearDown(() async {
        await cubit.close();
        await authChanges.close();
        meals.dispose();
      });

      await pumpEventQueue();
      expect(cubit.state.waterGlasses, 4);
      expect(cubit.state.waterGoal, 9);

      currentUser = 'user-b';
      authChanges.add(currentUser);
      await pumpEventQueue();
      expect(cubit.state.waterGlasses, 2);
      expect(cubit.state.waterGoal, 7);

      currentUser = null;
      authChanges.add(null);
      await pumpEventQueue();
      expect(cubit.state.waterGlasses, 0);
      expect(cubit.state.weightKg, isNull);
    },
  );

  test(
    'weekly calories derive from meals and clear after deleting them',
    () async {
      const user = 'weekly-user';
      final meals = MealRepository.forTesting(userIdProvider: () => user);
      meals.addMeal(
        meal: const MealAnalysis(
          name: 'Lunch',
          summary: '',
          calories: 500,
          protein: 20,
          carbs: 50,
          fat: 10,
          healthScore: 8,
        ),
        imagePath: '',
      );
      final cubit = TrackingCubit(
        userIdProvider: () => user,
        userIdChanges: const Stream<String?>.empty(),
        mealRepository: meals,
        readValue: (_) async => null,
        writeValue: (_, _) async {},
      );
      addTearDown(() async {
        await cubit.close();
        meals.dispose();
      });
      await pumpEventQueue();
      expect(cubit.state.weeklyCalories.last, 500);
      expect(cubit.state.loggedDays, 1);
      expect(cubit.state.weeklyMealCount, 1);
      expect(cubit.state.averageProtein, 20);
      expect(cubit.state.averageCarbs, 50);
      expect(cubit.state.averageFat, 10);

      meals.removeMeal(meals.meals.single.id);
      await pumpEventQueue();
      expect(cubit.state.weeklyCalories.last, 0);
      expect(cubit.state.loggedDays, 0);
      expect(cubit.state.weeklyMealCount, 0);
    },
  );

  test(
    'a slow previous-user storage read cannot overwrite current tracking',
    () async {
      final oldWaterRead = Completer<String?>();
      final values = <String, String>{
        'water_user-b_${_today()}': '3',
        'water_goal_user-b_${_today()}': '8',
      };
      String? currentUser = 'user-a';
      final authChanges = StreamController<String?>.broadcast();
      final meals = MealRepository.forTesting(
        userIdProvider: () => currentUser,
      );
      final cubit = TrackingCubit(
        userIdProvider: () => currentUser,
        userIdChanges: authChanges.stream,
        readValue: (key) => key == 'water_user-a_${_today()}'
            ? oldWaterRead.future
            : Future.value(values[key]),
        writeValue: (key, value) async => values[key] = value,
        mealRepository: meals,
      );
      addTearDown(() async {
        await cubit.close();
        await authChanges.close();
        meals.dispose();
      });

      currentUser = 'user-b';
      authChanges.add(currentUser);
      await pumpEventQueue();
      expect(cubit.state.waterGlasses, 3);

      oldWaterRead.complete('8');
      await pumpEventQueue();
      expect(cubit.state.waterGlasses, 3);
    },
  );

  test('logging weight twice on the same day replaces today’s entry', () async {
    final values = <String, String>{};
    const user = 'weight-user';
    final meals = MealRepository.forTesting(userIdProvider: () => user);
    final cubit = TrackingCubit(
      userIdProvider: () => user,
      userIdChanges: const Stream<String?>.empty(),
      mealRepository: meals,
      readValue: (key) async => values[key],
      writeValue: (key, value) async => values[key] = value,
    );
    addTearDown(() async {
      await cubit.close();
      meals.dispose();
    });
    await cubit.logWeight(72.5);
    await cubit.logWeight(71.8);
    final records = (jsonDecode(values['weights_$user']!) as List)
        .cast<Map<String, dynamic>>();
    expect(records, hasLength(1));
    expect((records.single['kg'] as num).toDouble(), 71.8);
    expect(cubit.state.weightKg, 71.8);
  });

  test('HomeState copyWith can explicitly clear a saved plan', () {
    final plan = const NutritionPlanCalculator().calculate(
      goal: NutritionGoal.maintain,
      gender: NutritionGender.female,
      age: 30,
      heightCm: 165,
      currentWeightKg: 65,
      targetWeightKg: 65,
      activityLevel: ActivityLevel.moderate,
      pace: GoalPace.normal,
      startedAt: DateTime(2026, 12, 27),
    );
    expect(HomeState(plan: plan).copyWith(clearPlan: true).plan, isNull);
  });

  test(
    'HomeState stores one-time plan prompt dismissal without clearing plan',
    () {
      const state = HomeState(planPromptDismissed: false, isLoaded: true);
      final dismissed = state.copyWith(planPromptDismissed: true);

      expect(dismissed.planPromptDismissed, isTrue);
      expect(dismissed.isLoaded, isTrue);
      expect(dismissed.plan, isNull);
    },
  );
}

String _today() {
  final now = DateTime.now();
  return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
}
