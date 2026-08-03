import 'package:flutter/material.dart';
import 'package:health_care_app/core/helper/app_colors.dart';
import 'package:health_care_app/models/home_model.dart';

class DailyIntakeCard extends StatelessWidget {
  final HomeData data;

  const DailyIntakeCard({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .05),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.local_fire_department_outlined,
                color: AppColors.primary,
                size: 30,
              ),

              const SizedBox(width: 10),

              const Expanded(
                child: Text(
                  "Daily Intake",
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                ),
              ),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: .20),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: .20),
                  ),
                ),
                child: Text(
                  "Target: ${data.targetCalories} kcal",
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 35),

          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: "${data.calories}",
                  style: const TextStyle(
                    fontSize: 64,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),

                const TextSpan(
                  text: " kcal consumed",
                  style: TextStyle(fontSize: 24, color: AppColors.secondary),
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              minHeight: 14,
              value: data.caloriesProgress,
              backgroundColor: AppColors.secondary.withValues(alpha: .20),
              valueColor: const AlwaysStoppedAnimation(AppColors.primary),
            ),
          ),

          const SizedBox(height: 12),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "0",
                style: TextStyle(fontSize: 16, color: AppColors.secondary),
              ),

              Text(
                "${data.remainingCalories} remaining",
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.secondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
