import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:health_care_app/models/nutrition_plan.dart';

class PlanRepository {
  PlanRepository({FlutterSecureStorage? storage, this.read, this.write})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;
  final Future<String?> Function(String key)? read;
  final Future<void> Function(String key, String value)? write;

  String _key(String userId) => 'nutrition_plan_$userId';

  Future<NutritionPlan?> load(String userId) async {
    final key = _key(userId);
    final value = read == null
        ? await _storage.read(key: key)
        : await read!(key);
    if (value == null) return null;
    try {
      return NutritionPlan.fromJson(jsonDecode(value) as Map<String, dynamic>);
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    } on StateError {
      return null;
    }
  }

  Future<void> save(String userId, NutritionPlan plan) async {
    final key = _key(userId);
    final value = jsonEncode(plan.toJson());
    if (write != null) {
      await write!(key, value);
    } else {
      await _storage.write(key: key, value: value);
    }
  }
}
