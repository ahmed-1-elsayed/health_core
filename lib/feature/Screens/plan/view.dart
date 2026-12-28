import 'package:firebase_auth/firebase_auth.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:health_care_app/core/helper/app_colors.dart';
import 'package:health_care_app/core/helper/app_text.dart';
import 'package:health_care_app/feature/Screens/plan/plan_cubit.dart';
import 'package:health_care_app/models/nutrition_plan.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:health_care_app/core/helper/unit_converter.dart';

class MyPlanScreen extends StatelessWidget {
  const MyPlanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) {
      return Scaffold(body: Center(child: Text('signInToManagePlan'.tr())));
    }
    return BlocProvider(
      create: (_) => PlanCubit(userId: userId),
      child: const _PlanForm(),
    );
  }
}

class _PlanForm extends StatefulWidget {
  const _PlanForm();

  @override
  State<_PlanForm> createState() => _PlanFormState();
}

class _PlanFormState extends State<_PlanForm> {
  final _formKey = GlobalKey<FormState>();
  final _age = TextEditingController(text: '30');
  final _height = TextEditingController(text: '170');
  final _weight = TextEditingController(text: '70');
  final _target = TextEditingController(text: '65');
  final _calories = TextEditingController();
  final _protein = TextEditingController();
  final _carbs = TextEditingController();
  final _fat = TextEditingController();
  NutritionGoal _goal = NutritionGoal.loseWeight;
  NutritionGender _gender = NutritionGender.female;
  ActivityLevel _activity = ActivityLevel.moderate;
  GoalPace _pace = GoalPace.normal;
  bool _manual = false;
  NutritionPlan? _preview;
  bool _initialized = false;
  bool _imperial = false;
  bool _unitPreferenceLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadUnits();
  }

  Future<void> _loadUnits() async {
    try {
      final units = await const FlutterSecureStorage().read(key: 'nutri_units');
      if (!mounted) return;
      setState(() {
        _imperial = units == 'lb / ft';
        _unitPreferenceLoaded = true;
      });
    } catch (_) {
      // Metric is the safe default when the preference cannot be read.
      if (mounted) setState(() => _unitPreferenceLoaded = true);
    }
  }

  @override
  void dispose() {
    for (final controller in [
      _age,
      _height,
      _weight,
      _target,
      _calories,
      _protein,
      _carbs,
      _fat,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  void _hydrate(NutritionPlan plan) {
    _goal = plan.goal;
    _gender = plan.gender;
    _activity = plan.activityLevel;
    _pace = plan.pace;
    _age.text = '${plan.age}';
    _height.text = _format(
      _imperial
          ? UnitConverter.centimetersToFeet(plan.heightCm)
          : plan.heightCm,
    );
    _weight.text = _format(
      _imperial
          ? UnitConverter.kilogramsToPounds(plan.currentWeightKg)
          : plan.currentWeightKg,
    );
    _target.text = _format(
      _imperial
          ? UnitConverter.kilogramsToPounds(plan.targetWeightKg)
          : plan.targetWeightKg,
    );
    _calories.text = '${plan.calories}';
    _protein.text = '${plan.protein}';
    _carbs.text = '${plan.carbs}';
    _fat.text = '${plan.fat}';
    _manual = plan.manualOverride;
    _preview = plan;
  }

  void _calculate() {
    final plan = const NutritionPlanCalculator().calculate(
      goal: _goal,
      gender: _gender,
      age: int.tryParse(_age.text) ?? 30,
      heightCm: _heightCm,
      currentWeightKg: _weightKg,
      targetWeightKg: _targetWeightKg,
      activityLevel: _activity,
      pace: _pace,
      startedAt: DateTime.now(),
    );
    setState(() {
      _preview = plan;
      if (!_manual) _setMacroControllers(plan);
    });
  }

  double get _heightCm {
    final value = double.tryParse(_height.text) ?? 170;
    return _imperial ? UnitConverter.feetToCentimeters(value) : value;
  }

  double get _weightKg {
    final value = double.tryParse(_weight.text) ?? 70;
    return _imperial ? UnitConverter.poundsToKilograms(value) : value;
  }

  double get _targetWeightKg {
    final value = double.tryParse(_target.text) ?? 70;
    return _imperial ? UnitConverter.poundsToKilograms(value) : value;
  }

  String _format(double value) =>
      value.toStringAsFixed(1).replaceFirst(RegExp(r'\.0$'), '');

  void _setMacroControllers(NutritionPlan plan) {
    _calories.text = '${plan.calories}';
    _protein.text = '${plan.protein}';
    _carbs.text = '${plan.carbs}';
    _fat.text = '${plan.fat}';
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    _calculate();
    final base = _preview!;
    final plan = _manual
        ? const NutritionPlanCalculator().overrideTargets(
            base,
            calories: int.parse(_calories.text),
            protein: int.parse(_protein.text),
            carbs: int.parse(_carbs.text),
            fat: int.parse(_fat.text),
          )
        : base;
    await context.read<PlanCubit>().save(plan);
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('myPlanTitle'.tr(), style: AppTextStyles.headlineSmall),
        backgroundColor: AppColors.background,
      ),
      body: BlocBuilder<PlanCubit, PlanState>(
        builder: (context, state) {
          if (!_unitPreferenceLoaded) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.isLoading && !_initialized) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.error != null && !_initialized) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(state.error!.tr()),
                  TextButton(
                    onPressed: context.read<PlanCubit>().load,
                    child: Text('retry'.tr()),
                  ),
                ],
              ),
            );
          }
          if (!_initialized) {
            if (state.plan != null) _hydrate(state.plan!);
            _preview = const NutritionPlanCalculator().calculate(
              goal: _goal,
              gender: _gender,
              age: int.tryParse(_age.text) ?? 30,
              heightCm: _heightCm,
              currentWeightKg: _weightKg,
              targetWeightKg: _targetWeightKg,
              activityLevel: _activity,
              pace: _pace,
              startedAt: DateTime.now(),
            );
            if (!_manual) _setMacroControllers(_preview!);
            _initialized = true;
          }
          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 20, 32),
              children: [
                Text(
                  'yourNutritionTailored'.tr(),
                  style: AppTextStyles.bodyLarge,
                ),
                const SizedBox(height: 16),
                _choice<NutritionGoal>(
                  'goal'.tr(),
                  _goal,
                  NutritionGoal.values,
                  (v) {
                    setState(() => _goal = v);
                    _calculate();
                  },
                  _goalLabel,
                ),
                _choice<NutritionGender>(
                  'gender'.tr(),
                  _gender,
                  NutritionGender.values,
                  (v) {
                    setState(() => _gender = v);
                    _calculate();
                  },
                  (v) => v.name.tr(),
                ),
                _choice<ActivityLevel>(
                  'activity'.tr(),
                  _activity,
                  ActivityLevel.values,
                  (v) {
                    setState(() => _activity = v);
                    _calculate();
                  },
                  (v) => v.name.tr(),
                ),
                _choice<GoalPace>('pace'.tr(), _pace, GoalPace.values, (v) {
                  setState(() => _pace = v);
                  _calculate();
                }, (v) => v.name.tr()),
                _numberField(_age, 'age'.tr(), 'years'.tr()),
                _numberField(_height, 'height'.tr(), _imperial ? 'ft' : 'cm'),
                _numberField(
                  _weight,
                  'currentWeight'.tr(),
                  _imperial ? 'lb' : 'kg',
                ),
                _numberField(
                  _target,
                  'targetWeight'.tr(),
                  _imperial ? 'lb' : 'kg',
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('manualTargetOverride'.tr()),
                  subtitle: Text('editCalculatedTargets'.tr()),
                  value: _manual,
                  onChanged: (value) => setState(() {
                    _manual = value;
                    if (!value && _preview != null) {
                      _setMacroControllers(_preview!);
                    }
                  }),
                ),
                if (_manual) ...[
                  _numberField(_calories, 'calories'.tr(), 'kcal'),
                  _numberField(_protein, 'protein'.tr(), 'g'),
                  _numberField(_carbs, 'carbs'.tr(), 'g'),
                  _numberField(_fat, 'fat'.tr(), 'g'),
                ],
                const SizedBox(height: 12),
                if (_preview != null)
                  Card(
                    color: AppColors.tertiary,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'dailyPreview'.tr(),
                            style: AppTextStyles.headlineSmall,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${_manual ? (_calories.text.isEmpty ? _preview!.calories : _calories.text) : _preview!.calories} kcal',
                          ),
                          Text(
                            '${'protein'.tr()} ${_manual ? _protein.text : _preview!.protein}g · ${'carbs'.tr()} ${_manual ? _carbs.text : _preview!.carbs}g · ${'fat'.tr()} ${_manual ? _fat.text : _preview!.fat}g',
                          ),
                          if (_preview!.estimatedWeeksToTarget > 0)
                            Text(
                              'estimatedTime'.tr(
                                args: ['${_preview!.estimatedWeeksToTarget}'],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 20),
                FilledButton(onPressed: _save, child: Text('savePlan'.tr())),
                if (state.error != null)
                  Text(
                    state.error!,
                    style: const TextStyle(color: AppColors.error),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _choice<T>(
    String label,
    T value,
    List<T> values,
    ValueChanged<T> onChanged,
    String Function(T) text,
  ) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: DropdownButtonFormField<T>(
      initialValue: value,
      decoration: InputDecoration(labelText: label),
      items: values
          .map((item) => DropdownMenuItem(value: item, child: Text(text(item))))
          .toList(),
      onChanged: (item) {
        if (item != null) {
          onChanged(item);
        }
      },
    ),
  );

  Widget _numberField(
    TextEditingController controller,
    String label,
    String suffix,
  ) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(labelText: label, suffixText: suffix),
      validator: (value) {
        final number = double.tryParse(value ?? '');
        if (number == null) return 'validValue'.tr();
        if (label == 'age'.tr() && (number < 16 || number > 100)) {
          return 'ageRangeError'.tr();
        }
        if (label == 'calories'.tr() && (number < 1000 || number > 10000)) {
          return 'calorieRangeError'.tr();
        }
        final weightNumber = _imperial
            ? UnitConverter.poundsToKilograms(number)
            : number;
        if ((label == 'currentWeight'.tr() || label == 'targetWeight'.tr()) &&
            (weightNumber < 25 || weightNumber > 350)) {
          return 'weightRangeError'.tr();
        }
        final heightNumber = _imperial
            ? UnitConverter.feetToCentimeters(number)
            : number;
        if (label == 'height'.tr() &&
            (heightNumber < 100 || heightNumber > 250)) {
          return 'heightRangeError'.tr();
        }
        final allowsZeroMacro = [
          'protein'.tr(),
          'carbs'.tr(),
          'fat'.tr(),
        ].contains(label);
        if (number < 0 || (number == 0 && !allowsZeroMacro)) {
          return 'validValue'.tr();
        }
        return null;
      },
    ),
  );

  String _goalLabel(NutritionGoal value) => switch (value) {
    NutritionGoal.loseWeight => 'goalLose'.tr(),
    NutritionGoal.maintain => 'goalMaintain'.tr(),
    NutritionGoal.gainMuscle => 'goalGain'.tr(),
  };
}
