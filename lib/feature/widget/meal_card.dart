import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:health_care_app/core/helper/app_colors.dart';
import 'package:health_care_app/core/helper/app_motion.dart';
import 'package:health_care_app/core/helper/app_text.dart';

class MealCard extends StatelessWidget {
  final String? imagePath;
  final String? name;
  final String? summary;
  final int? calories;
  final int? protein;
  final int? carbs;
  final int? fat;
  final int? healthScore;

  const MealCard({
    super.key,
    this.imagePath,
    this.name,
    this.summary,
    this.calories,
    this.protein,
    this.carbs,
    this.fat,
    this.healthScore,
  });

  @override
  Widget build(BuildContext context) {
    return StaggeredFadeRise(
      index: 0,
      child: Container(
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
              child: _MealImage(imagePath: imagePath),
            ),
            const SizedBox(height: 16),
            Text(
              name ?? 'mealFallbackName'.tr(),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.headlineSmall,
            ),
            const SizedBox(height: 6),
            Text(
              summary ?? 'mealFallbackSummary'.tr(),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.bodySmall,
            ),
            const SizedBox(height: 16),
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
                    child: _NutritionItem(
                      title: 'calories'.tr(),
                      value: '${calories ?? 480}',
                    ),
                  ),
                  _statDivider(),
                  Expanded(
                    child: _NutritionItem(
                      title: 'protein'.tr(),
                      value: '${protein ?? 42} g',
                    ),
                  ),
                  _statDivider(),
                  Expanded(
                    child: _NutritionItem(
                      title: 'carbs'.tr(),
                      value: '${carbs ?? 35} g',
                    ),
                  ),
                  _statDivider(),
                  Expanded(
                    child: _NutritionItem(
                      title: 'fat'.tr(),
                      value: '${fat ?? 12} g',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: AppColors.lightGreen,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.eco_rounded,
                    color: AppColors.primary,
                    size: 17,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'healthScore'.tr(),
                    style: AppTextStyles.labelSmall.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${healthScore?.clamp(0, 10) ?? '—'}/10',
                    style: AppTextStyles.labelMedium.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statDivider() => Container(
    width: 1,
    height: 30,
    color: AppColors.white,
    margin: const EdgeInsetsDirectional.symmetric(horizontal: 4),
  );
}

class _MealImage extends StatelessWidget {
  final String? imagePath;

  const _MealImage({this.imagePath});

  @override
  Widget build(BuildContext context) {
    if (imagePath != null && imagePath!.isNotEmpty) {
      return Image.file(
        File(imagePath!),
        height: 180,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _imagePlaceholder(),
      );
    }

    return _imagePlaceholder();
  }

  Widget _imagePlaceholder() => Container(
    height: 180,
    width: double.infinity,
    color: AppColors.field,
    child: const Icon(Icons.restaurant, size: 56, color: AppColors.grey),
  );
}

class _NutritionItem extends StatelessWidget {
  final String title;
  final String value;

  const _NutritionItem({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.bodyLarge.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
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
