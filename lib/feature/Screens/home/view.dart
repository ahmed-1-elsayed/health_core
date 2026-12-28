import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:health_care_app/core/helper/app_colors.dart';
import 'package:health_care_app/core/helper/app_motion.dart';
import 'package:health_care_app/core/helper/app_text.dart';
import 'package:health_care_app/core/helper/unit_converter.dart';
import 'package:health_care_app/feature/Screens/chat/data/repository/meal_repository.dart';
import 'package:health_care_app/feature/Screens/home/cubit/home_cubit.dart';
import 'package:health_care_app/feature/Screens/home/cubit/home_state.dart';
import 'package:health_care_app/feature/Screens/home/cubit/tracking_cubit.dart';
import 'package:health_care_app/feature/Screens/plan/view.dart';
import 'package:health_care_app/feature/widget/daily_intake_card.dart';
import 'package:health_care_app/feature/widget/header.dart';
import 'package:health_care_app/feature/widget/nutrition_card.dart';
import 'package:health_care_app/models/meal_analysis.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, this.onNavigate});

  final ValueChanged<int>? onNavigate;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: BlocBuilder<HomeCubit, HomeState>(
          builder: (context, state) {
            final meals = MealRepository.instance.todayMeals;
            final user = FirebaseAuth.instance.currentUser;
            final name = user?.displayName?.trim().isNotEmpty == true
                ? user!.displayName!.trim().split(' ').first
                : 'there'.tr();
            final now = DateTime.now();
            return SingleChildScrollView(
              padding: const EdgeInsetsDirectional.only(bottom: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Header(),
                  Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      18,
                      10,
                      18,
                      20,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'goodDay'.tr(args: [name]),
                          style: AppTextStyles.headlineSmall.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          DateFormat.yMMMMEEEEd(
                            context.locale.languageCode,
                          ).format(now),
                          style: AppTextStyles.bodySmall,
                        ),
                        const SizedBox(height: 16),
                        if (state.plan != null)
                          ActionChip(
                            avatar: const Icon(Icons.track_changes, size: 18),
                            label: Text(
                              '${_goalLabel(state.plan!.goal)} · ${state.plan!.calories} kcal',
                            ),
                            onPressed: () => _openPlan(context),
                          )
                        else if (state.isLoaded && !state.planPromptDismissed)
                          Card(
                            color: AppColors.tertiary,
                            child: ListTile(
                              leading: const Icon(
                                Icons.flag_outlined,
                                color: AppColors.primary,
                              ),
                              title: Text('planSetupTitle'.tr()),
                              subtitle: Text('planSetupBody'.tr()),
                              trailing: IconButton(
                                tooltip: 'skip'.tr(),
                                icon: const Icon(Icons.close),
                                onPressed: context
                                    .read<HomeCubit>()
                                    .dismissPlanPrompt,
                              ),
                              onTap: () => _openPlan(context),
                            ),
                          ),
                        const SizedBox(height: 12),
                        StaggeredFadeRise(
                          index: 0,
                          child: PressScale(
                            child: DailyIntakeCard(
                              data: state.data,
                              onTap: () => _openPlan(context),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: NutritionCard(
                                title: 'proteinLeft'.tr(),
                                current: state.data.protein,
                                target: state.data.targetProtein,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: NutritionCard(
                                title: 'carbsLeft'.tr(),
                                current: state.data.carbs,
                                target: state.data.targetCarbs,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: NutritionCard(
                                title: 'fatLeft'.tr(),
                                current: state.data.fat,
                                target: state.data.targetFat,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        BlocBuilder<TrackingCubit, TrackingState>(
                          builder: (context, tracking) => Column(
                            children: [
                              _TrackingCard(
                                title: 'water'.tr(),
                                icon: Icons.water_drop_outlined,
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        'glasses'.tr(
                                          args: [
                                            '${tracking.waterGlasses}',
                                            '${tracking.waterGoal}',
                                          ],
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: 'removeGlass'.tr(),
                                      onPressed: () => context
                                          .read<TrackingCubit>()
                                          .adjustWater(-1),
                                      icon: const Icon(
                                        Icons.remove_circle_outline,
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: 'addGlass'.tr(),
                                      onPressed: () => context
                                          .read<TrackingCubit>()
                                          .adjustWater(1),
                                      icon: const Icon(
                                        Icons.add_circle_outline,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 10),
                              _TrackingCard(
                                title: 'weight'.tr(),
                                icon: Icons.monitor_weight_outlined,
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        tracking.weightKg == null
                                            ? 'logFirstWeight'.tr()
                                            : _formatWeightProgress(
                                                tracking.weightKg!,
                                                state.plan?.currentWeightKg ??
                                                    tracking.startWeightKg ??
                                                    tracking.weightKg!,
                                                tracking.units,
                                              ),
                                        maxLines: 2,
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () => _logWeight(
                                        context,
                                        units: tracking.units,
                                        currentKg: tracking.weightKg,
                                      ),
                                      child: Text('log'.tr()),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 10),
                              _TrackingCard(
                                title: 'last7Days'.tr(),
                                icon: Icons.bar_chart_rounded,
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: SizedBox(
                                        height: 54,
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                          children: tracking.weeklyCalories.map((
                                            value,
                                          ) {
                                            final maxValue = tracking
                                                .weeklyCalories
                                                .fold<int>(
                                                  1,
                                                  (a, b) => a > b ? a : b,
                                                );
                                            return Expanded(
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 2,
                                                    ),
                                                child: Container(
                                                  height: value == 0
                                                      ? 4
                                                      : (value / maxValue * 48)
                                                            .clamp(4, 48)
                                                            .toDouble(),
                                                  decoration: BoxDecoration(
                                                    color: AppColors.secondary,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          4,
                                                        ),
                                                  ),
                                                ),
                                              ),
                                            );
                                          }).toList(),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Text(
                                      'daysLogged'.tr(
                                        args: ['${tracking.loggedDays}'],
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        Row(
                          children: [
                            Expanded(
                              child: _QuickAction(
                                icon: Icons.camera_alt_outlined,
                                label: 'scanMealPhoto'.tr(),
                                onTap: () => onNavigate?.call(1),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _QuickAction(
                                icon: Icons.chat_bubble_outline,
                                label: 'askAi'.tr(),
                                onTap: () => onNavigate?.call(1),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _QuickAction(
                                icon: Icons.add_circle_outline,
                                label: 'addMeal'.tr(),
                                onTap: () => _addMeal(context),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 22),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'todaysMeals'.tr(),
                              style: AppTextStyles.headlineSmall,
                            ),
                            TextButton(
                              onPressed: () => onNavigate?.call(2),
                              child: Text('history'.tr()),
                            ),
                          ],
                        ),
                        if (meals.isEmpty)
                          _emptyMeals()
                        else
                          ...meals.reversed
                              .take(4)
                              .map(
                                (saved) => _MealTile(
                                  meal: saved.meal,
                                  imagePath: saved.imagePath,
                                  onEdit: () =>
                                      _editMeal(context, saved.id, saved.meal),
                                  onDelete: () =>
                                      _confirmDeleteMeal(context, saved.id),
                                ),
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

  Future<void> _openPlan(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const MyPlanScreen()),
    );
    if (context.mounted) context.read<HomeCubit>().refresh();
  }

  Future<void> _addMeal(BuildContext context) async {
    final meal = await showModalBottomSheet<MealAnalysis>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _MealEditor(),
    );
    if (meal == null) return;
    MealRepository.instance.addMeal(meal: meal, imagePath: '');
  }

  Future<void> _editMeal(
    BuildContext context,
    String id,
    MealAnalysis existing,
  ) async {
    final meal = await showModalBottomSheet<MealAnalysis>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _MealEditor(existing: existing),
    );
    if (meal != null) MealRepository.instance.updateMeal(id, meal);
  }

  Future<void> _confirmDeleteMeal(BuildContext context, String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('delete'.tr()),
        content: Text('confirmDeleteMeal'.tr()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text('cancel'.tr()),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text('delete'.tr()),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      MealRepository.instance.removeMeal(id);
    }
  }

  Future<void> _logWeight(
    BuildContext context, {
    required String units,
    required double? currentKg,
  }) async {
    final imperial = units == 'lb / ft';
    final initial = currentKg == null
        ? null
        : (imperial ? UnitConverter.kilogramsToPounds(currentKg) : currentKg)
              .toStringAsFixed(1);
    // The dialog owns its controller: disposing it here right after
    // showDialog returns crashes during the exit animation
    // (_dependents.isEmpty), same bug as Edit Display Name.
    final value = await showDialog<double>(
      context: context,
      builder: (_) => _LogWeightDialog(imperial: imperial, initial: initial),
    );
    if (value != null && context.mounted) {
      await context.read<TrackingCubit>().logWeight(
        imperial ? UnitConverter.poundsToKilograms(value) : value,
      );
    }
  }

  Widget _emptyMeals() => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text('noMealsToday'.tr()),
  );

  String _formatWeightProgress(
    double currentKg,
    double baselineKg,
    String units,
  ) {
    final imperial = units == 'lb / ft';
    final current = imperial
        ? UnitConverter.kilogramsToPounds(currentKg)
        : currentKg;
    final delta = imperial
        ? UnitConverter.kilogramsToPounds(currentKg - baselineKg)
        : currentKg - baselineKg;
    final unit = imperial ? 'lb' : 'kg';
    return 'weightSinceStart'.tr(
      args: [current.toStringAsFixed(1), unit, delta.toStringAsFixed(1), unit],
    );
  }

  String _goalLabel(dynamic goal) => switch (goal.toString().split('.').last) {
    'loseWeight' => 'goalLose'.tr(),
    'gainMuscle' => 'goalGain'.tr(),
    _ => 'goalMaintain'.tr(),
  };
}

class _LogWeightDialog extends StatefulWidget {
  const _LogWeightDialog({required this.imperial, this.initial});

  final bool imperial;
  final String? initial;

  @override
  State<_LogWeightDialog> createState() => _LogWeightDialogState();
}

class _LogWeightDialogState extends State<_LogWeightDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initial ?? '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text('logWeight'.tr()),
    content: TextField(
      controller: _controller,
      autofocus: true,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: 'weightLabel'.tr(args: [widget.imperial ? 'lb' : 'kg']),
      ),
      onSubmitted: (text) =>
          Navigator.pop(context, double.tryParse(text.replaceAll(',', '.'))),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text('cancel'.tr()),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(
          context,
          double.tryParse(_controller.text.replaceAll(',', '.')),
        ),
        child: Text('save'.tr()),
      ),
    ],
  );
}

class _TrackingCard extends StatelessWidget {
  const _TrackingCard({
    required this.title,
    required this.icon,
    required this.child,
  });
  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsetsDirectional.all(14),
    decoration: BoxDecoration(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: AppColors.primary, size: 20),
            const SizedBox(width: 8),
            Text(
              title,
              style: AppTextStyles.labelMedium.copyWith(
                color: AppColors.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        child,
      ],
    ),
  );
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.white,
    borderRadius: BorderRadius.circular(16),
    child: InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: 6,
          vertical: 12,
        ),
        child: Column(
          children: [
            Icon(icon, color: AppColors.primary),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.labelSmall,
            ),
          ],
        ),
      ),
    ),
  );
}

class _MealTile extends StatelessWidget {
  const _MealTile({
    required this.meal,
    required this.imagePath,
    required this.onEdit,
    required this.onDelete,
  });
  final MealAnalysis meal;
  final String imagePath;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => Card(
    color: AppColors.white,
    child: ListTile(
      leading: imagePath.isEmpty
          ? const CircleAvatar(
              backgroundColor: AppColors.tertiary,
              child: Icon(Icons.restaurant, color: AppColors.primary),
            )
          : ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.file(
                File(imagePath),
                width: 48,
                height: 48,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const Icon(Icons.restaurant),
              ),
            ),
      title: Text(meal.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        'mealScore'.tr(args: ['${meal.calories}', '${meal.healthScore}']),
      ),
      trailing: PopupMenuButton<String>(
        onSelected: (value) => value == 'edit' ? onEdit() : onDelete(),
        itemBuilder: (_) => [
          PopupMenuItem(value: 'edit', child: Text('edit'.tr())),
          PopupMenuItem(value: 'delete', child: Text('delete'.tr())),
        ],
      ),
    ),
  );
}

class _MealEditor extends StatefulWidget {
  const _MealEditor({this.existing});
  final MealAnalysis? existing;

  @override
  State<_MealEditor> createState() => _MealEditorState();
}

class _MealEditorState extends State<_MealEditor> {
  late final List<TextEditingController> _controllers;
  @override
  void initState() {
    super.initState();
    final meal = widget.existing;
    _controllers = [
      TextEditingController(text: meal?.name ?? ''),
      TextEditingController(text: meal == null ? '' : '${meal.calories}'),
      TextEditingController(text: meal == null ? '' : '${meal.protein}'),
      TextEditingController(text: meal == null ? '' : '${meal.carbs}'),
      TextEditingController(text: meal == null ? '' : '${meal.fat}'),
      TextEditingController(text: meal == null ? '' : '${meal.healthScore}'),
    ];
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsetsDirectional.fromSTEB(
      20,
      24,
      20,
      MediaQuery.viewInsetsOf(context).bottom + 24,
    ),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            widget.existing == null ? 'addMeal'.tr() : 'edit'.tr(),
            style: AppTextStyles.headlineSmall,
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < _controllers.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: TextField(
                controller: _controllers[i],
                keyboardType: i == 0
                    ? TextInputType.text
                    : const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: [
                    'mealName'.tr(),
                    'calories'.tr(),
                    '${'protein'.tr()} (g)',
                    '${'carbs'.tr()} (g)',
                    '${'fat'.tr()} (g)',
                    'scoreRange'.tr(),
                  ][i],
                ),
              ),
            ),
          FilledButton(
            onPressed: () {
              final name = _controllers[0].text.trim();
              final nums = _controllers
                  .skip(1)
                  .map((c) => int.tryParse(c.text.trim()))
                  .toList();
              if (name.isEmpty || nums.take(4).any((v) => v == null || v < 0)) {
                return;
              }
              Navigator.pop(
                context,
                MealAnalysis(
                  name: name,
                  summary: 'manualMealSummary'.tr(),
                  calories: nums[0]!,
                  protein: nums[1]!,
                  carbs: nums[2]!,
                  fat: nums[3]!,
                  healthScore: (nums[4] ?? 0).clamp(0, 10),
                ),
              );
            },
            child: Text('saveMeal'.tr()),
          ),
        ],
      ),
    ),
  );
}
