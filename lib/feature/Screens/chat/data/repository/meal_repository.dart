import 'dart:async';
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:health_care_app/models/meal_analysis.dart';

class SavedMeal {
  final String id;
  final MealAnalysis meal;
  final String imagePath;
  final DateTime date;

  const SavedMeal({
    required this.id,
    required this.meal,
    required this.imagePath,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'meal': meal.toJson(),
    'imagePath': imagePath,
    'date': date.toIso8601String(),
  };

  factory SavedMeal.fromJson(Map<String, dynamic> json) => SavedMeal(
    id: json['id'] as String,
    meal: MealAnalysis.fromJson(json['meal'] as Map<String, dynamic>),
    imagePath: json['imagePath'] as String? ?? '',
    date: DateTime.parse(json['date'] as String),
  );
}

class MealRepository {
  MealRepository._()
    : _clock = DateTime.now,
      _userIdProvider = null,
      _storage = const FlutterSecureStorage() {
    _currentUserId = FirebaseAuth.instance.currentUser?.uid;
    if (_currentUserId != null) unawaited(_loadUser(_currentUserId!));
    _authSubscription = FirebaseAuth.instance.authStateChanges().listen((user) {
      final newUserId = user?.uid;
      if (newUserId != _currentUserId) {
        _currentUserId = newUserId;
        if (newUserId != null) unawaited(_loadUser(newUserId));
        _controller.add(meals);
      }
    });
  }

  MealRepository.forTesting({
    DateTime Function()? clock,
    this._userIdProvider,
    this._storage,
  }) : _clock = clock ?? DateTime.now;

  static final MealRepository instance = MealRepository._();

  final DateTime Function() _clock;
  final String? Function()? _userIdProvider;
  final FlutterSecureStorage? _storage;
  final Map<String, List<SavedMeal>> _mealsByUser = {};
  String? _currentUserId;
  StreamSubscription<User?>? _authSubscription;

  final StreamController<List<SavedMeal>> _controller =
      StreamController<List<SavedMeal>>.broadcast();

  Stream<List<SavedMeal>> get mealsStream => _controller.stream;

  String? get _activeUserId {
    if (_userIdProvider != null) return _userIdProvider();
    return _currentUserId ?? FirebaseAuth.instance.currentUser?.uid;
  }

  List<SavedMeal> get _activeMeals {
    final userId = _activeUserId;
    if (userId == null) return const [];
    return _mealsByUser.putIfAbsent(userId, () => []);
  }

  List<SavedMeal> get meals => List.unmodifiable(_activeMeals);

  List<SavedMeal> get todayMeals {
    final now = _clock();
    return _activeMeals
        .where((e) => _isSameLocalDay(e.date.toLocal(), now))
        .toList(growable: false);
  }

  static bool _isSameLocalDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  void addMeal({required MealAnalysis meal, required String imagePath}) {
    final userId = _activeUserId;
    if (userId == null) return;

    _mealsByUser
        .putIfAbsent(userId, () => [])
        .add(
          SavedMeal(
            id: '${_clock().microsecondsSinceEpoch}_${_mealsByUser[userId]!.length}',
            meal: meal,
            imagePath: imagePath,
            date: _clock(),
          ),
        );

    _controller.add(meals);
    unawaited(_persist(userId));
  }

  void clearMeals() {
    final userId = _activeUserId;
    if (userId == null) return;

    _mealsByUser[userId]?.clear();
    _controller.add(meals);
    unawaited(_persist(userId));
  }

  Future<void> clearUserData(String userId) async {
    _mealsByUser.remove(userId);
    if (_currentUserId == userId) _controller.add(const []);
    await _storage?.delete(key: 'saved_meals_$userId');
  }

  void updateMeal(String id, MealAnalysis meal) {
    final userId = _activeUserId;
    if (userId == null) return;
    final list = _activeMeals;
    final index = list.indexWhere((item) => item.id == id);
    if (index < 0) return;
    list[index] = SavedMeal(
      id: id,
      meal: meal,
      imagePath: list[index].imagePath,
      date: list[index].date,
    );
    _controller.add(meals);
    unawaited(_persist(userId));
  }

  void removeMeal(String id) {
    final userId = _activeUserId;
    if (userId == null) return;
    _activeMeals.removeWhere((item) => item.id == id);
    _controller.add(meals);
    unawaited(_persist(userId));
  }

  Future<void> _loadUser(String userId) async {
    final storage = _storage;
    if (storage == null) return;
    try {
      final raw = await storage.read(key: 'saved_meals_$userId');
      if (raw == null) return;
      final decoded = jsonDecode(raw) as List<dynamic>;
      _mealsByUser[userId] = decoded
          .map((item) => SavedMeal.fromJson(item as Map<String, dynamic>))
          .toList();
      if (_activeUserId == userId) _controller.add(meals);
    } catch (_) {
      _mealsByUser[userId] = [];
      if (_activeUserId == userId) _controller.add(meals);
    }
  }

  Future<void> _persist(String userId) async {
    final storage = _storage;
    if (storage == null) return;
    await storage.write(
      key: 'saved_meals_$userId',
      value: jsonEncode(
        (_mealsByUser[userId] ?? []).map((e) => e.toJson()).toList(),
      ),
    );
  }

  int get totalCalories =>
      todayMeals.fold(0, (sum, e) => sum + e.meal.calories);

  int get totalProtein => todayMeals.fold(0, (sum, e) => sum + e.meal.protein);

  int get totalCarbs => todayMeals.fold(0, (sum, e) => sum + e.meal.carbs);

  int get totalFat => todayMeals.fold(0, (sum, e) => sum + e.meal.fat);

  void dispose() {
    _authSubscription?.cancel();
    _controller.close();
  }
}
