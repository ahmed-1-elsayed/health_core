import 'package:equatable/equatable.dart';
import 'package:health_care_app/models/home_model.dart';
import 'package:health_care_app/models/nutrition_plan.dart';

class HomeState extends Equatable {
  final HomeData data;
  final NutritionPlan? plan;
  final bool planPromptDismissed;
  final bool isLoaded;

  const HomeState({
    this.data = const HomeData(calories: 0, protein: 0, carbs: 0, fat: 0),
    this.plan,
    this.planPromptDismissed = false,
    this.isLoaded = false,
  });

  HomeState copyWith({
    HomeData? data,
    NutritionPlan? plan,
    bool clearPlan = false,
    bool? planPromptDismissed,
    bool? isLoaded,
  }) {
    return HomeState(
      data: data ?? this.data,
      plan: clearPlan ? null : plan ?? this.plan,
      planPromptDismissed: planPromptDismissed ?? this.planPromptDismissed,
      isLoaded: isLoaded ?? this.isLoaded,
    );
  }

  @override
  List<Object?> get props => [data, plan, planPromptDismissed, isLoaded];
}
