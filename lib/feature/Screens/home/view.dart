import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:health_care_app/core/helper/app_colors.dart';
import 'package:health_care_app/feature/Screens/home/cubit/home_cubit.dart';
import 'package:health_care_app/feature/Screens/home/cubit/home_state.dart';
import 'package:health_care_app/feature/widget/daily_intake_card.dart';
import 'package:health_care_app/feature/widget/header.dart';
import 'package:health_care_app/feature/widget/nutrition_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: BlocBuilder<HomeCubit, HomeState>(
          builder: (context, state) {
            return SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 20),
              child: Column(
                children: [
                  const Header(),

                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        _buildWelcomeCard(),

                        const SizedBox(height: 24),

                        DailyIntakeCard(data: state.data),

                        const SizedBox(height: 24),

                        NutritionCard(
                          title: 'Protein',
                          current: state.data.protein,
                          target: state.data.targetProtein,
                        ),

                        const SizedBox(height: 16),

                        NutritionCard(
                          title: 'Carbs',
                          current: state.data.carbs,
                          target: state.data.targetCarbs,
                        ),

                        const SizedBox(height: 16),

                        NutritionCard(
                          title: 'Fat',
                          current: state.data.fat,
                          target: state.data.targetFat,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildWelcomeCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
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
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
              color: AppColors.lightGreen,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.eco, color: AppColors.primary, size: 32),
          ),

          const SizedBox(width: 18),

          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "👋 Welcome!",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),

                SizedBox(height: 12),

                Text(
                  "Track your meals with AI and monitor your daily nutrition progress.",
                  style: TextStyle(
                    fontSize: 17,
                    height: 1.5,
                    color: AppColors.hometext,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
