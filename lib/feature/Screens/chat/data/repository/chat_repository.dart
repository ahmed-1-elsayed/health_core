import 'dart:io';

import 'package:health_care_app/feature/Screens/chat/data/datasource/gemini_service.dart';
import 'package:health_care_app/models/chat_message.dart';
import 'package:health_care_app/models/meal_analysis.dart';

class ChatRepository {
  static const int maxHistoryMessages = 10;

  final GeminiService _geminiService;

  ChatRepository({GeminiService? geminiService})
    : _geminiService = geminiService ?? GeminiService();

  Future<String> send(String prompt, {List<ChatMessage> history = const []}) {
    final boundedHistory = _buildHistoryContents(history);
    return _geminiService.ask(prompt, history: boundedHistory);
  }

  Future<MealAnalysis> analyzeFoodImage({required File image, String? prompt}) {
    return _geminiService.analyzeFoodImage(image: image, prompt: prompt);
  }

  List<Map<String, dynamic>> _buildHistoryContents(List<ChatMessage> history) {
    final recent = history.length > maxHistoryMessages
        ? history.sublist(history.length - maxHistoryMessages)
        : history;

    final contents = <Map<String, dynamic>>[];

    for (final message in recent) {
      String? text;
      if (message.type == MessageType.text) {
        final trimmed = message.message.trim();
        if (trimmed.isNotEmpty) text = trimmed;
      } else if (message.type == MessageType.meal &&
          message.mealAnalysis != null) {
        final meal = message.mealAnalysis!;
        text =
            'Analyzed meal: ${meal.name} (${meal.calories} kcal, '
            'protein: ${meal.protein}g, carbs: ${meal.carbs}g, '
            'fat: ${meal.fat}g, healthScore: ${meal.healthScore}/10). '
            '${meal.summary}';
      }

      if (text == null) continue;

      contents.add({
        'role': message.isUser ? 'user' : 'model',
        'parts': [
          {'text': text},
        ],
      });
    }

    return contents;
  }
}
