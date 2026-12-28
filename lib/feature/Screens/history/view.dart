import 'dart:io';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:health_care_app/core/helper/app_colors.dart';
import 'package:health_care_app/core/helper/app_motion.dart';
import 'package:health_care_app/core/helper/app_text.dart';
import 'package:health_care_app/feature/Screens/history/cubit/history_cubit.dart';
import 'package:health_care_app/feature/Screens/history/cubit/history_state.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: ValueKey(context.locale.languageCode),
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('mealHistory'.tr(), style: AppTextStyles.headlineSmall),
        centerTitle: true,
        backgroundColor: AppColors.background,
        elevation: 0,
      ),
      body: BlocBuilder<HistoryCubit, HistoryState>(
        builder: (context, state) {
          if (state.meals.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsetsDirectional.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: const BoxDecoration(
                        color: AppColors.tertiary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.history_rounded,
                        color: AppColors.primary,
                        size: 34,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'noMealsAnalyzed'.tr(),
                      style: AppTextStyles.bodyLarge.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'historyEmptyBody'.tr(),
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodySmall,
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 20, 24),
            itemCount: state.meals.length,
            itemBuilder: (context, index) {
              final meal = state.meals[index];

              return StaggeredFadeRise(
                index: index,
                child: PressScale(
                  child: Container(
                    margin: const EdgeInsetsDirectional.only(bottom: 16),
                    padding: const EdgeInsetsDirectional.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppColors.border),
                      boxShadow: const [
                        BoxShadow(
                          color: AppColors.shadow,
                          blurRadius: 14,
                          offset: Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.file(
                            File(meal.imagePath),
                            width: double.infinity,
                            height: 150,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Container(
                              width: double.infinity,
                              height: 150,
                              color: AppColors.tertiary,
                              child: const Icon(
                                Icons.restaurant_rounded,
                                color: AppColors.primary,
                                size: 36,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                meal.meal.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.bodyLarge.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            _HealthScoreChip(score: meal.meal.healthScore),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          meal.meal.summary,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.bodySmall.copyWith(height: 1.4),
                        ),
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsetsDirectional.symmetric(
                            horizontal: 8,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.tertiary,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: _HistoryStat(
                                  title: 'calories'.tr(),
                                  value: '${meal.meal.calories}',
                                ),
                              ),
                              _statDivider(),
                              Expanded(
                                child: _HistoryStat(
                                  title: 'protein'.tr(),
                                  value: '${meal.meal.protein}g',
                                ),
                              ),
                              _statDivider(),
                              Expanded(
                                child: _HistoryStat(
                                  title: 'carbs'.tr(),
                                  value: '${meal.meal.carbs}g',
                                ),
                              ),
                              _statDivider(),
                              Expanded(
                                child: _HistoryStat(
                                  title: 'fat'.tr(),
                                  value: '${meal.meal.fat}g',
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            const Icon(
                              Icons.schedule_rounded,
                              size: 15,
                              color: AppColors.grey,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              DateFormat.yMMMd(
                                context.locale.languageCode,
                              ).add_jm().format(meal.date.toLocal()),
                              style: AppTextStyles.labelSmall,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

Widget _statDivider() => Container(
  width: 1,
  height: 30,
  color: AppColors.white,
  margin: const EdgeInsetsDirectional.symmetric(horizontal: 4),
);

class _HealthScoreChip extends StatelessWidget {
  final int score;

  const _HealthScoreChip({required this.score});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 10,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: AppColors.lightGreen,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        'score'.tr(args: ['${score.clamp(0, 10)}']),
        style: AppTextStyles.labelSmall.copyWith(
          color: AppColors.primary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _HistoryStat extends StatelessWidget {
  final String title;
  final String value;

  const _HistoryStat({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.labelMedium.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.labelSmall,
        ),
      ],
    );
  }
}
