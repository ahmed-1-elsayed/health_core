import 'dart:io';

import 'package:health_care_app/feature/Screens/chat/data/datasource/gemini_service.dart';
import 'package:health_care_app/models/meal_analysis.dart';

class ChatRepository {
  final GeminiService _geminiService;

  ChatRepository({GeminiService? geminiService})
    : _geminiService = geminiService ?? GeminiService();

  Future<String> send(String prompt) {
    return _geminiService.ask(prompt);
  }

  Future<MealAnalysis> analyzeFoodImage({required File image, String? prompt}) {
    return _geminiService.analyzeFoodImage(image: image, prompt: prompt);
  }
}
