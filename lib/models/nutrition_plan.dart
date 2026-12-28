enum NutritionGoal { loseWeight, maintain, gainMuscle }

enum NutritionGender { female, male }

enum ActivityLevel { sedentary, light, moderate, active, veryActive }

enum GoalPace { slow, normal, fast }

class NutritionPlan {
  const NutritionPlan({
    required this.goal,
    required this.gender,
    required this.age,
    required this.heightCm,
    required this.currentWeightKg,
    required this.targetWeightKg,
    required this.activityLevel,
    required this.pace,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.startedAt,
    this.manualOverride = false,
  });

  final NutritionGoal goal;
  final NutritionGender gender;
  final int age;
  final double heightCm;
  final double currentWeightKg;
  final double targetWeightKg;
  final ActivityLevel activityLevel;
  final GoalPace pace;
  final int calories;
  final int protein;
  final int carbs;
  final int fat;
  final DateTime startedAt;
  final bool manualOverride;

  int get estimatedWeeksToTarget {
    final difference = (targetWeightKg - currentWeightKg).abs();
    if (difference < 0.1 || goal == NutritionGoal.maintain) return 0;
    final kgPerWeek = switch (pace) {
      GoalPace.slow => 0.25,
      GoalPace.normal => 0.5,
      GoalPace.fast => 0.75,
    };
    return (difference / kgPerWeek).ceil();
  }

  Map<String, dynamic> toJson() => {
    'goal': goal.name,
    'gender': gender.name,
    'age': age,
    'heightCm': heightCm,
    'currentWeightKg': currentWeightKg,
    'targetWeightKg': targetWeightKg,
    'activityLevel': activityLevel.name,
    'pace': pace.name,
    'calories': calories,
    'protein': protein,
    'carbs': carbs,
    'fat': fat,
    'startedAt': startedAt.toIso8601String(),
    'manualOverride': manualOverride,
  };

  factory NutritionPlan.fromJson(Map<String, dynamic> json) => NutritionPlan(
    goal: NutritionGoal.values.byName(json['goal'] as String),
    gender: NutritionGender.values.byName(json['gender'] as String),
    age: json['age'] as int,
    heightCm: (json['heightCm'] as num).toDouble(),
    currentWeightKg: (json['currentWeightKg'] as num).toDouble(),
    targetWeightKg: (json['targetWeightKg'] as num).toDouble(),
    activityLevel: ActivityLevel.values.byName(json['activityLevel'] as String),
    pace: GoalPace.values.byName(json['pace'] as String),
    calories: json['calories'] as int,
    protein: json['protein'] as int,
    carbs: json['carbs'] as int,
    fat: json['fat'] as int,
    startedAt: DateTime.parse(json['startedAt'] as String),
    manualOverride: json['manualOverride'] as bool? ?? false,
  );
}

class NutritionPlanCalculator {
  const NutritionPlanCalculator();

  NutritionPlan calculate({
    required NutritionGoal goal,
    required NutritionGender gender,
    required int age,
    required double heightCm,
    required double currentWeightKg,
    required double targetWeightKg,
    required ActivityLevel activityLevel,
    required GoalPace pace,
    required DateTime startedAt,
  }) {
    if (age < 16 || age > 100 || heightCm <= 0 || currentWeightKg <= 0) {
      throw ArgumentError('Enter a valid age, height, and weight.');
    }
    const activityFactors = {
      ActivityLevel.sedentary: 1.2,
      ActivityLevel.light: 1.375,
      ActivityLevel.moderate: 1.55,
      ActivityLevel.active: 1.725,
      ActivityLevel.veryActive: 1.9,
    };
    final offset = gender == NutritionGender.male ? 5 : -161;
    final bmr = 10 * currentWeightKg + 6.25 * heightCm - 5 * age + offset;
    final maintenance = bmr * activityFactors[activityLevel]!;
    final adjustment = switch (pace) {
      GoalPace.slow => 250,
      GoalPace.normal => 400,
      GoalPace.fast => 500,
    };
    final calories = switch (goal) {
      NutritionGoal.loseWeight => (maintenance - adjustment).round().clamp(
        gender == NutritionGender.female ? 1200 : 1500,
        10000,
      ),
      NutritionGoal.maintain => maintenance.round().clamp(1200, 10000),
      NutritionGoal.gainMuscle => (maintenance + adjustment).round().clamp(
        1200,
        10000,
      ),
    };
    final protein =
        (currentWeightKg * (goal == NutritionGoal.loseWeight ? 1.8 : 1.6))
            .round();
    final fat = ((calories * 0.28) / 9).round();
    final carbs = ((calories - protein * 4 - fat * 9) / 4).round().clamp(
      0,
      1000,
    );
    return NutritionPlan(
      goal: goal,
      gender: gender,
      age: age,
      heightCm: heightCm,
      currentWeightKg: currentWeightKg,
      targetWeightKg: targetWeightKg,
      activityLevel: activityLevel,
      pace: pace,
      calories: calories,
      protein: protein,
      carbs: carbs,
      fat: fat,
      startedAt: startedAt,
    );
  }

  NutritionPlan overrideTargets(
    NutritionPlan plan, {
    required int calories,
    required int protein,
    required int carbs,
    required int fat,
  }) {
    if (calories < 1000 ||
        calories > 10000 ||
        protein < 0 ||
        carbs < 0 ||
        fat < 0) {
      throw ArgumentError('Enter valid calorie and macro targets.');
    }
    return NutritionPlan(
      goal: plan.goal,
      gender: plan.gender,
      age: plan.age,
      heightCm: plan.heightCm,
      currentWeightKg: plan.currentWeightKg,
      targetWeightKg: plan.targetWeightKg,
      activityLevel: plan.activityLevel,
      pace: plan.pace,
      calories: calories,
      protein: protein,
      carbs: carbs,
      fat: fat,
      startedAt: plan.startedAt,
      manualOverride: true,
    );
  }
}
