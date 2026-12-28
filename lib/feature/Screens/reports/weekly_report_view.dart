import 'package:material_ui/material_ui.dart';
import 'package:health_care_app/core/helper/app_colors.dart';
import 'package:health_care_app/core/helper/app_text.dart';
import 'package:health_care_app/feature/Screens/home/cubit/tracking_cubit.dart';
import 'package:health_care_app/core/helper/unit_converter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';

class WeeklyReportView extends StatelessWidget {
  const WeeklyReportView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('weeklyReport'.tr())),
      body: BlocBuilder<TrackingCubit, TrackingState>(
        builder: (context, state) {
          final values = state.weeklyCalories;
          final maxValue = values.fold<int>(
            1,
            (maximum, value) => value > maximum ? value : maximum,
          );
          final total = values.fold<int>(0, (sum, value) => sum + value);
          final averageCalories = total / 7;
          final imperial = state.units == 'lb / ft';
          final weightChange = state.weightHistoryKg.length < 2
              ? null
              : state.weightHistoryKg.last - state.weightHistoryKg.first;
          final displayedWeightChange = weightChange == null
              ? null
              : imperial
              ? UnitConverter.kilogramsToPounds(weightChange)
              : weightChange;
          final unit = imperial ? 'lb' : 'kg';
          final minWeight = state.weightHistoryKg.isEmpty
              ? 0.0
              : state.weightHistoryKg.reduce((a, b) => a < b ? a : b);
          final maxWeight = state.weightHistoryKg.isEmpty
              ? 0.0
              : state.weightHistoryKg.reduce((a, b) => a > b ? a : b);
          return ListView(
            padding: const EdgeInsetsDirectional.all(20),
            children: [
              Text(
                'weeklyReportTitle'.tr(),
                style: AppTextStyles.headlineSmall.copyWith(
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 16),
              if (state.weeklyMealCount == 0)
                Padding(
                  padding: const EdgeInsetsDirectional.only(bottom: 12),
                  child: Text('noWeeklyData'.tr(), textAlign: TextAlign.start),
                ),
              Card(
                color: AppColors.white,
                child: ListTile(
                  title: Text(
                    'weeklyMealCount'.tr(args: ['${state.weeklyMealCount}']),
                  ),
                  subtitle: Text('averageCalories'.tr()),
                  trailing: Text('${averageCalories.round()} kcal'),
                ),
              ),
              Card(
                color: AppColors.white,
                child: ListTile(
                  title: Text('daysTracked'.tr()),
                  trailing: Text('${state.loggedDays}/7'),
                ),
              ),
              const SizedBox(height: 20),
              Text('caloriesPerDay'.tr(), style: AppTextStyles.labelMedium),
              const SizedBox(height: 12),
              SizedBox(
                height: 180,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (final value in values)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsetsDirectional.symmetric(
                            horizontal: 3,
                          ),
                          child: Tooltip(
                            message: '$value kcal',
                            child: Container(
                              height: value == 0
                                  ? 4
                                  : (value / maxValue * 160).clamp(4, 160),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(5),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text('macroAverages'.tr(), style: AppTextStyles.labelMedium),
              const SizedBox(height: 8),
              Card(
                color: AppColors.white,
                child: Padding(
                  padding: const EdgeInsetsDirectional.all(16),
                  child: Text(
                    '${'protein'.tr()}: ${state.averageProtein.toStringAsFixed(1)}g · '
                    '${'carbs'.tr()}: ${state.averageCarbs.toStringAsFixed(1)}g · '
                    '${'fat'.tr()}: ${state.averageFat.toStringAsFixed(1)}g',
                  ),
                ),
              ),
              if (displayedWeightChange != null) ...[
                Card(
                  color: AppColors.white,
                  child: ListTile(
                    title: Text('weightChange'.tr()),
                    trailing: Text(
                      '${displayedWeightChange >= 0 ? '+' : ''}${displayedWeightChange.toStringAsFixed(1)} $unit',
                    ),
                  ),
                ),
              ],
              Card(
                color: AppColors.white,
                child: ListTile(
                  title: Text('waterToday'.tr()),
                  trailing: Text('${state.waterGlasses}/${state.waterGoal}'),
                ),
              ),
              const SizedBox(height: 20),
              Text('weightHistory'.tr(), style: AppTextStyles.labelMedium),
              const SizedBox(height: 8),
              if (state.weightHistoryKg.isEmpty)
                Text('noWeightHistory'.tr())
              else
                SizedBox(
                  height: 100,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (final weight in state.weightHistoryKg)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsetsDirectional.symmetric(
                              horizontal: 4,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Text(
                                  (imperial
                                          ? UnitConverter.kilogramsToPounds(
                                              weight,
                                            )
                                          : weight)
                                      .toStringAsFixed(1),
                                  style: AppTextStyles.labelSmall,
                                ),
                                const SizedBox(height: 4),
                                Container(
                                  height: maxWeight == minWeight
                                      ? 36
                                      : 12 +
                                            ((weight - minWeight) /
                                                    (maxWeight - minWeight) *
                                                    52)
                                                .clamp(0, 52),
                                  decoration: BoxDecoration(
                                    color: AppColors.secondary,
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
