import 'package:flutter_test/flutter_test.dart';
import 'package:health_care_app/feature/Screens/plan/plan_repository.dart';
import 'package:health_care_app/models/nutrition_plan.dart';

void main() {
  const calculator = NutritionPlanCalculator();
  final now = DateTime(2026, 12, 27);

  NutritionPlan calculate(
    NutritionGoal goal, {
    double weight = 70,
    double target = 65,
    GoalPace pace = GoalPace.normal,
  }) => calculator.calculate(
    goal: goal,
    gender: NutritionGender.female,
    age: 30,
    heightCm: 165,
    currentWeightKg: weight,
    targetWeightKg: target,
    activityLevel: ActivityLevel.moderate,
    pace: pace,
    startedAt: now,
  );

  test('calculates weight-loss, maintenance, and muscle-gain targets', () {
    final lose = calculate(NutritionGoal.loseWeight);
    final maintain = calculate(NutritionGoal.maintain);
    final gain = calculate(NutritionGoal.gainMuscle);
    expect(lose.calories, lessThan(maintain.calories));
    expect(gain.calories, greaterThan(maintain.calories));
    expect(lose.protein, greaterThan(0));
    expect(lose.carbs, greaterThanOrEqualTo(0));
    expect(lose.fat, greaterThan(0));
  });

  test('clamps low targets to safe minimums and estimates weeks', () {
    final plan = calculator.calculate(
      goal: NutritionGoal.loseWeight,
      gender: NutritionGender.female,
      age: 80,
      heightCm: 140,
      currentWeightKg: 45,
      targetWeightKg: 35,
      activityLevel: ActivityLevel.sedentary,
      pace: GoalPace.fast,
      startedAt: now,
    );
    expect(plan.calories, greaterThanOrEqualTo(1200));
    expect(plan.estimatedWeeksToTarget, 14);
  });

  test('manual override sets the user values and rejects invalid calories', () {
    final manual = calculator.overrideTargets(
      calculate(NutritionGoal.maintain),
      calories: 1900,
      protein: 130,
      carbs: 180,
      fat: 70,
    );
    expect(manual.manualOverride, isTrue);
    expect(
      [manual.calories, manual.protein, manual.carbs, manual.fat],
      [1900, 130, 180, 70],
    );
    expect(
      () => calculator.overrideTargets(
        manual,
        calories: 900,
        protein: 100,
        carbs: 100,
        fat: 50,
      ),
      throwsArgumentError,
    );
  });

  test('plan repository persists and restores JSON per user', () async {
    final values = <String, String>{};
    final repository = PlanRepository(
      read: (key) async => values[key],
      write: (key, value) async => values[key] = value,
    );
    final plan = calculate(NutritionGoal.gainMuscle, weight: 70, target: 74);
    await repository.save('user-a', plan);
    expect(await repository.load('user-a'), isNotNull);
    final restored = await repository.load('user-a');
    expect(restored!.calories, plan.calories);
    expect(restored.goal, NutritionGoal.gainMuscle);
    expect(await repository.load('user-b'), isNull);
  });
}
