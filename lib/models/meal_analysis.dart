import 'dart:convert';

import 'package:equatable/equatable.dart';

class MealAnalysis extends Equatable {
  final String name;
  final String summary;
  final int calories;
  final int protein;
  final int carbs;
  final int fat;
  final int healthScore;

  const MealAnalysis({
    required this.name,
    required this.summary,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.healthScore,
  });

  factory MealAnalysis.fromGeminiText(String text) {
    final jsonText = _extractJson(text);
    final data = jsonDecode(jsonText) as Map<String, dynamic>;

    return MealAnalysis(
      name: _readString(data, 'name', fallback: 'Analyzed Meal'),
      summary: _readString(data, 'summary', fallback: 'AI nutrition estimate'),
      calories: _readInt(data, 'calories'),
      protein: _readInt(data, 'protein'),
      carbs: _readInt(data, 'carbs'),
      fat: _readInt(data, 'fat'),
      healthScore: _readInt(data, 'healthScore'),
    );
  }

  static String _extractJson(String text) {
    final trimmed = text.trim();
    final fencedMatch = RegExp(
      r'```(?:json)?\s*([\s\S]*?)\s*```',
      caseSensitive: false,
    ).firstMatch(trimmed);

    if (fencedMatch != null) {
      return fencedMatch.group(1)!.trim();
    }

    final start = trimmed.indexOf('{');
    final end = trimmed.lastIndexOf('}');

    if (start >= 0 && end > start) {
      return trimmed.substring(start, end + 1);
    }

    return trimmed;
  }

  static String _readString(
    Map<String, dynamic> data,
    String key, {
    required String fallback,
  }) {
    final value = data[key];

    if (value is String && value.trim().isNotEmpty) {
      return value.trim();
    }

    return fallback;
  }

  static int _readInt(Map<String, dynamic> data, String key) {
    final value = data[key];

    if (value is int) return value;
    if (value is double) return value.round();
    if (value is String) {
      final number = RegExp(r'\d+').firstMatch(value)?.group(0);
      return int.tryParse(number ?? '') ?? 0;
    }

    return 0;
  }

  @override
  List<Object> get props => [
    name,
    summary,
    calories,
    protein,
    carbs,
    fat,
    healthScore,
  ];
}
