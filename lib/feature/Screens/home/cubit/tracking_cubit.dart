import 'dart:async';
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:health_care_app/feature/Screens/chat/data/repository/meal_repository.dart';

class TrackingState {
  const TrackingState({
    this.waterGlasses = 0,
    this.waterGoal = 8,
    this.weightKg,
    this.startWeightKg,
    this.weeklyCalories = const [],
    this.loggedDays = 0,
    this.weeklyMealCount = 0,
    this.averageProtein = 0,
    this.averageCarbs = 0,
    this.averageFat = 0,
    this.weightHistoryKg = const [],
    this.units = 'kg / cm',
  });

  final int waterGlasses;
  final int waterGoal;
  final double? weightKg;
  final double? startWeightKg;
  final List<int> weeklyCalories;
  final int loggedDays;
  final int weeklyMealCount;
  final double averageProtein;
  final double averageCarbs;
  final double averageFat;
  final List<double> weightHistoryKg;
  final String units;
}

class TrackingCubit extends Cubit<TrackingState> {
  TrackingCubit({
    FlutterSecureStorage? storage,
    this.readValue,
    this.writeValue,
    Stream<String?>? userIdChanges,
    String? Function()? userIdProvider,
    MealRepository? mealRepository,
  }) : _storage = storage ?? const FlutterSecureStorage(),
       _userIdProvider = userIdProvider ?? _firebaseUserId,
       _mealRepository = mealRepository ?? MealRepository.instance,
       super(const TrackingState()) {
    _currentUid = _userIdProvider();
    _mealSubscription = _mealRepository.mealsStream.listen((_) {
      unawaited(_loadCurrentUser());
    });
    final changes = userIdChanges ?? _firebaseUserIdChanges();
    if (changes != null) {
      _authSubscription = changes.listen(_handleUserChange);
    }
    unawaited(_loadCurrentUser());
  }

  final FlutterSecureStorage _storage;
  final Future<String?> Function(String key)? readValue;
  final Future<void> Function(String key, String value)? writeValue;
  final String? Function() _userIdProvider;
  final MealRepository _mealRepository;
  late final StreamSubscription<List<SavedMeal>> _mealSubscription;
  StreamSubscription<String?>? _authSubscription;
  String? _currentUid;
  int _userGeneration = 0;

  static String? _firebaseUserId() {
    try {
      return FirebaseAuth.instance.currentUser?.uid;
    } catch (_) {
      return null;
    }
  }

  static Stream<String?>? _firebaseUserIdChanges() {
    try {
      return FirebaseAuth.instance.authStateChanges().map((user) => user?.uid);
    } catch (_) {
      return null;
    }
  }

  String _day(DateTime value) =>
      '${value.year}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';

  Future<String?> _read(String key) =>
      readValue == null ? _storage.read(key: key) : readValue!(key);

  Future<void> _write(String key, String value) => writeValue == null
      ? _storage.write(key: key, value: value)
      : writeValue!(key, value);

  void _handleUserChange(String? uid) {
    if (uid == _currentUid || isClosed) return;
    _currentUid = uid;
    _userGeneration++;
    emit(const TrackingState());
    unawaited(_loadCurrentUser());
  }

  bool _isCurrent(String? uid, int generation) =>
      !isClosed &&
      uid == _currentUid &&
      uid == _userIdProvider() &&
      generation == _userGeneration;

  Future<void> load() => _loadCurrentUser();

  void updateUnits(String value) {
    if (isClosed) return;
    emit(
      TrackingState(
        waterGlasses: state.waterGlasses,
        waterGoal: state.waterGoal,
        weightKg: state.weightKg,
        startWeightKg: state.startWeightKg,
        weeklyCalories: state.weeklyCalories,
        loggedDays: state.loggedDays,
        weeklyMealCount: state.weeklyMealCount,
        averageProtein: state.averageProtein,
        averageCarbs: state.averageCarbs,
        averageFat: state.averageFat,
        weightHistoryKg: state.weightHistoryKg,
        units: value,
      ),
    );
  }

  Future<void> _loadCurrentUser() async {
    final uid = _currentUid;
    if (uid == null) return;
    final generation = _userGeneration;
    final today = _day(DateTime.now());
    try {
      final values = await Future.wait([
        _read('water_${uid}_$today'),
        _read('water_goal_${uid}_$today'),
        _read('weights_$uid'),
        _read('nutri_units'),
      ]);
      if (!_isCurrent(uid, generation)) return;

      final weights = values[2] == null
          ? <Map<String, dynamic>>[]
          : (jsonDecode(values[2]!) as List).cast<Map<String, dynamic>>();
      final recentCalories = _weeklyMealCalories();
      final sortedWeights = [...weights]
        ..sort((a, b) => (a['date'] as String).compareTo(b['date'] as String));
      final weeklyMeals = _weeklyMeals();
      final mealCount = weeklyMeals.length;
      emit(
        TrackingState(
          waterGlasses: int.tryParse(values[0] ?? '') ?? 0,
          waterGoal: int.tryParse(values[1] ?? '') ?? 8,
          weightKg: sortedWeights.isEmpty
              ? null
              : (sortedWeights.last['kg'] as num).toDouble(),
          startWeightKg: sortedWeights.isEmpty
              ? null
              : (sortedWeights.first['kg'] as num).toDouble(),
          weeklyCalories: recentCalories,
          loggedDays: recentCalories.where((value) => value > 0).length,
          weeklyMealCount: mealCount,
          averageProtein: mealCount == 0
              ? 0
              : weeklyMeals.fold<int>(
                      0,
                      (sum, saved) => sum + saved.meal.protein,
                    ) /
                    mealCount,
          averageCarbs: mealCount == 0
              ? 0
              : weeklyMeals.fold<int>(
                      0,
                      (sum, saved) => sum + saved.meal.carbs,
                    ) /
                    mealCount,
          averageFat: mealCount == 0
              ? 0
              : weeklyMeals.fold<int>(0, (sum, saved) => sum + saved.meal.fat) /
                    mealCount,
          weightHistoryKg: _weeklyWeightHistory(sortedWeights),
          units: values[3] == 'lb / ft' ? 'lb / ft' : 'kg / cm',
        ),
      );
      if (values[1] == null) {
        await _write('water_goal_${uid}_$today', '8');
      }
    } catch (_) {
      if (_isCurrent(uid, generation)) emit(const TrackingState());
    }
  }

  List<int> _weeklyMealCalories() {
    final meals = _weeklyMeals();
    return List.generate(7, (index) {
      final day = DateTime.now().subtract(Duration(days: 6 - index));
      return meals
          .where((meal) => _day(meal.date.toLocal()) == _day(day))
          .fold<int>(0, (total, meal) => total + meal.meal.calories);
    });
  }

  List<SavedMeal> _weeklyMeals() {
    final today = DateTime.now();
    final start = DateTime(
      today.year,
      today.month,
      today.day,
    ).subtract(const Duration(days: 6));
    return _mealRepository.meals
        .where((meal) {
          final date = meal.date.toLocal();
          return !date.isBefore(start) &&
              !date.isAfter(today.add(const Duration(days: 1)));
        })
        .toList(growable: false);
  }

  List<double> _weeklyWeightHistory(List<Map<String, dynamic>> weights) {
    final today = DateTime.now();
    final start = DateTime(
      today.year,
      today.month,
      today.day,
    ).subtract(const Duration(days: 6));
    return weights
        .where((entry) {
          final date = DateTime.tryParse(entry['date'] as String);
          return date != null && !date.isBefore(start);
        })
        .map((entry) => (entry['kg'] as num).toDouble())
        .toList(growable: false);
  }

  Future<void> adjustWater(int delta) async {
    final uid = _currentUid;
    if (uid == null) return;
    final generation = _userGeneration;
    final count = (state.waterGlasses + delta).clamp(0, 30);
    await _write('water_${uid}_${_day(DateTime.now())}', '$count');
    if (!_isCurrent(uid, generation)) return;
    emit(
      TrackingState(
        waterGlasses: count,
        waterGoal: state.waterGoal,
        weightKg: state.weightKg,
        startWeightKg: state.startWeightKg,
        weeklyCalories: _weeklyMealCalories(),
        loggedDays: _weeklyMealCalories().where((value) => value > 0).length,
        weeklyMealCount: _weeklyMeals().length,
        averageProtein: _weeklyAverage((meal) => meal.meal.protein),
        averageCarbs: _weeklyAverage((meal) => meal.meal.carbs),
        averageFat: _weeklyAverage((meal) => meal.meal.fat),
        weightHistoryKg: state.weightHistoryKg,
        units: state.units,
      ),
    );
  }

  double _weeklyAverage(int Function(SavedMeal meal) valueOf) {
    final meals = _weeklyMeals();
    if (meals.isEmpty) return 0;
    return meals.fold<int>(0, (sum, meal) => sum + valueOf(meal)) /
        meals.length;
  }

  Future<void> logWeight(double kg) async {
    final uid = _currentUid;
    if (uid == null || kg < 25 || kg > 350) return;
    final generation = _userGeneration;
    final key = 'weights_$uid';
    final data = await _read(key);
    if (!_isCurrent(uid, generation)) return;
    final records = data == null
        ? <Map<String, dynamic>>[]
        : (jsonDecode(data) as List).cast<Map<String, dynamic>>();
    final today = _day(DateTime.now());
    records.removeWhere((entry) => entry['date'] == today);
    records.add({'date': today, 'kg': kg});
    await _write(key, jsonEncode(records));
    if (!_isCurrent(uid, generation)) return;
    await _loadCurrentUser();
  }

  @override
  Future<void> close() async {
    await _authSubscription?.cancel();
    await _mealSubscription.cancel();
    return super.close();
  }
}
