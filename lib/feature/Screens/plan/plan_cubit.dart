import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:health_care_app/feature/Screens/plan/plan_repository.dart';
import 'package:health_care_app/models/nutrition_plan.dart';

class PlanState {
  const PlanState({this.plan, this.isLoading = false, this.error});
  final NutritionPlan? plan;
  final bool isLoading;
  final String? error;
}

class PlanCubit extends Cubit<PlanState> {
  PlanCubit({required this.userId, PlanRepository? repository})
    : _repository = repository ?? PlanRepository(),
      super(const PlanState(isLoading: true)) {
    load();
  }

  final String userId;
  final PlanRepository _repository;

  Future<void> load() async {
    emit(const PlanState(isLoading: true));
    try {
      final plan = await _repository.load(userId);
      if (!isClosed) emit(PlanState(plan: plan));
    } catch (_) {
      if (!isClosed) {
        emit(const PlanState(error: 'planLoadError'));
      }
    }
  }

  Future<void> save(NutritionPlan plan) async {
    emit(PlanState(plan: state.plan, isLoading: true));
    try {
      await _repository.save(userId, plan);
      if (!isClosed) emit(PlanState(plan: plan));
    } catch (_) {
      if (!isClosed) {
        emit(PlanState(plan: state.plan, error: 'planSaveError'));
      }
    }
  }
}
