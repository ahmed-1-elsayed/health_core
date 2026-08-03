import 'dart:io';

import 'package:flutter/material.dart';
import 'package:health_care_app/core/helper/app_colors.dart';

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
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: _MealImage(imagePath: imagePath),
          ),
          const SizedBox(height: 16),
          Text(
            name ?? 'Grilled Chicken Bowl',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            summary ?? 'High protein - Balanced meal',
            style: const TextStyle(color: Colors.grey, fontSize: 15),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: _NutritionItem(
                  title: 'Calories',
                  value: '${calories ?? 480}',
                ),
              ),
              Expanded(
                child: _NutritionItem(
                  title: 'Protein',
                  value: '${protein ?? 42} g',
                ),
              ),
              Expanded(
                child: _NutritionItem(
                  title: 'Carbs',
                  value: '${carbs ?? 35} g',
                ),
              ),
              Expanded(
                child: _NutritionItem(title: 'Fat', value: '${fat ?? 12} g'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                healthScore == null
                    ? 'View Details'
                    : 'Health Score ${healthScore!.clamp(0, 10)}/10',
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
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
      );
    }

    return Container(
      height: 180,
      width: double.infinity,
      color: Colors.grey.shade300,
      child: const Icon(Icons.restaurant, size: 60, color: Colors.grey),
    );
  }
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
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        const SizedBox(height: 4),
        Text(title, style: const TextStyle(color: Colors.grey)),
      ],
    );
  }
}
