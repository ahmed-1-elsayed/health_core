import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:health_care_app/feature/Screens/chat/data/repository/meal_repository.dart';
import 'package:health_care_app/feature/Screens/plan/plan_repository.dart';
import 'package:health_care_app/models/home_model.dart';
import 'package:health_care_app/models/nutrition_plan.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  final MealRepository _repository = MealRepository.instance;
  final PlanRepository _planRepository = PlanRepository();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  StreamSubscription? _subscription;

  HomeCubit() : super(const HomeState()) {
    _loadHome();

    _subscription = _repository.mealsStream.listen((_) {
      _loadHome();
    });
  }

  Future<void> refresh() => _loadHome();

  Future<void> _loadHome() async {
    NutritionPlan? plan;
    try {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      var promptDismissed = false;
      if (userId != null) {
        plan = await _planRepository.load(userId);
        promptDismissed =
            await _storage.read(key: 'plan_prompt_dismissed_$userId') == 'true';
      }
      if (isClosed) return;
      emit(
        state.copyWith(
          plan: plan,
          clearPlan: plan == null,
          planPromptDismissed: promptDismissed,
          isLoaded: true,
          data: _homeData(plan),
        ),
      );
      return;
    } catch (_) {
      // Home remains usable with default targets when secure storage is unavailable.
    }
    if (isClosed) return;
    emit(
      state.copyWith(
        plan: plan,
        clearPlan: plan == null,
        isLoaded: true,
        data: _homeData(plan),
      ),
    );
  }

  HomeData _homeData(NutritionPlan? plan) => HomeData(
    calories: _repository.totalCalories,
    protein: _repository.totalProtein,
    carbs: _repository.totalCarbs,
    fat: _repository.totalFat,
    targetCalories: plan?.calories ?? 2000,
    targetProtein: plan?.protein ?? 120,
    targetCarbs: plan?.carbs ?? 250,
    targetFat: plan?.fat ?? 65,
  );

  Future<void> dismissPlanPrompt() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    try {
      await _storage.write(key: 'plan_prompt_dismissed_$uid', value: 'true');
    } catch (_) {
      // A failed persistence write still dismisses this prompt for this session.
    }
    if (!isClosed) emit(state.copyWith(planPromptDismissed: true));
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    await super.close();
  }
}
