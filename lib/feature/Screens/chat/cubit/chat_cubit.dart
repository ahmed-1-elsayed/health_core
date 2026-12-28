import 'dart:async';
import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:health_care_app/feature/Screens/chat/cubit/chat_state.dart';
import 'package:health_care_app/feature/Screens/chat/data/repository/meal_repository.dart';
import 'package:health_care_app/models/chat_message.dart';
import 'package:health_care_app/models/meal_analysis.dart';
import 'package:health_care_app/feature/Screens/chat/data/repository/chat_repository.dart';
import 'package:health_care_app/feature/Screens/plan/plan_repository.dart';
import 'package:health_care_app/models/nutrition_plan.dart';

class ChatCubit extends Cubit<ChatState> {
  static const ChatMessage _initialGreeting = ChatMessage(
    type: MessageType.text,
    isUser: false,
    message: 'Hi there\nWhat would you like to eat today?',
  );

  final ChatRepository _chatRepository;
  final PlanRepository _planRepository = PlanRepository();
  StreamSubscription<String?>? _authSubscription;
  String? _currentUserId;
  int _sessionGeneration = 0;
  String? _responseLanguage;

  void setResponseLanguage(String languageCode) {
    _responseLanguage = languageCode == 'ar' ? 'ar' : 'en';
  }

  ChatCubit({ChatRepository? chatRepository, Stream<String?>? userIdChanges})
    : _chatRepository = chatRepository ?? ChatRepository(),
      super(const ChatState(messages: [_initialGreeting])) {
    final stream = userIdChanges ?? _defaultUserIdChanges();
    if (stream != null) {
      _authSubscription = stream.listen((newUserId) {
        if (newUserId != _currentUserId) {
          _currentUserId = newUserId;
          _sessionGeneration++;
          if (!isClosed) {
            emit(const ChatState(messages: [_initialGreeting]));
          }
        }
      });
    }
  }

  bool _isStaleSession(int sessionGeneration, String? userId) =>
      isClosed ||
      sessionGeneration != _sessionGeneration ||
      userId != _currentUserId;

  static Stream<String?>? _defaultUserIdChanges() {
    try {
      return FirebaseAuth.instance.authStateChanges().map((user) => user?.uid);
    } catch (_) {
      return null;
    }
  }

  Future<void> sendMessage(String text) async {
    final prompt = text.trim();

    if (prompt.isEmpty || state.isLoading) return;

    final sessionGeneration = _sessionGeneration;
    final userId = _currentUserId;

    final previousMessages = List<ChatMessage>.from(state.messages);
    final userMessages = List<ChatMessage>.from(previousMessages)
      ..add(ChatMessage(type: MessageType.text, isUser: true, message: prompt));

    emit(state.copyWith(messages: userMessages, isLoading: true));

    try {
      // If the user is asking for details about the last meal card we already showed,
      // return the same MealCard widget as the AI response instead of calling the API.
      final lastAi = previousMessages.reversed.firstWhere(
        (m) => !m.isUser,
        orElse: () => const ChatMessage(
          type: MessageType.text,
          isUser: false,
          message: '',
        ),
      );

      if (lastAi.type == MessageType.meal && _isMealDetailsRequest(prompt)) {
        final aiMessages = List<ChatMessage>.from(userMessages)
          ..add(
            ChatMessage(
              type: MessageType.meal,
              isUser: false,
              imagePath: lastAi.imagePath,
              mealAnalysis: lastAi.mealAnalysis,
            ),
          );

        emit(state.copyWith(messages: aiMessages, isLoading: false));
        return;
      }

      final lastMeal = _findLastMealAnalysis(previousMessages);
      NutritionPlan? plan;
      try {
        plan = userId == null ? null : await _planRepository.load(userId);
      } catch (_) {
        // AI chat remains usable if local storage is temporarily unavailable.
      }
      if (_isStaleSession(sessionGeneration, userId)) return;
      final languageInstruction = _responseLanguage == 'ar'
          ? '(Answer the user in Arabic.)\n'
          : '';
      final enrichedPrompt = _buildPromptWithPlan(
        '$languageInstruction${_buildPromptWithMealContext(prompt, lastMeal)}',
        plan,
      );

      final response = await _chatRepository.send(
        enrichedPrompt,
        history: previousMessages,
      );

      if (_isStaleSession(sessionGeneration, userId)) return;

      final aiMessages = List<ChatMessage>.from(userMessages)
        ..add(
          ChatMessage(type: MessageType.text, isUser: false, message: response),
        );

      emit(state.copyWith(messages: aiMessages, isLoading: false));
    } catch (error, stackTrace) {
      debugPrint('Gemini error: $error');
      debugPrintStack(stackTrace: stackTrace);

      if (_isStaleSession(sessionGeneration, userId)) return;

      final errorMessages = List<ChatMessage>.from(userMessages)
        ..add(
          ChatMessage(
            type: MessageType.text,
            isUser: false,
            message: _geminiErrorMessage(error),
          ),
        );

      emit(state.copyWith(messages: errorMessages, isLoading: false));
    }
  }

  Future<void> analyzeFoodImage(File image) async {
    if (state.isLoading) return;

    final sessionGeneration = _sessionGeneration;
    final userId = _currentUserId;

    final userMessages = List<ChatMessage>.from(state.messages)
      ..add(
        ChatMessage(
          type: MessageType.image,
          isUser: true,
          imagePath: image.path,
        ),
      );

    emit(state.copyWith(messages: userMessages, isLoading: true));

    try {
      NutritionPlan? plan;
      try {
        plan = userId == null ? null : await _planRepository.load(userId);
      } catch (_) {
        // Preserve the existing photo-analysis flow without optional context.
      }
      if (_isStaleSession(sessionGeneration, userId)) return;
      final prompt = plan == null
          ? null
          : 'Analyze this meal and include practical guidance relative to this user goal: '
                '${plan.goal.name}; daily targets ${plan.calories} kcal, '
                'protein ${plan.protein}g, carbs ${plan.carbs}g, fat ${plan.fat}g. '
                'Return the usual meal JSON response.';
      final response = await _chatRepository.analyzeFoodImage(
        image: image,
        prompt: prompt,
      );

      if (_isStaleSession(sessionGeneration, userId)) return;

      // Save meal locally
      MealRepository.instance.addMeal(meal: response, imagePath: image.path);

      final aiMessages = List<ChatMessage>.from(userMessages)
        ..add(
          ChatMessage(
            type: MessageType.meal,
            isUser: false,
            imagePath: image.path,
            mealAnalysis: response,
          ),
        );

      emit(state.copyWith(messages: aiMessages, isLoading: false));
    } catch (error, stackTrace) {
      debugPrint('Gemini image error: $error');
      debugPrintStack(stackTrace: stackTrace);

      if (_isStaleSession(sessionGeneration, userId)) return;

      final errorMessages = List<ChatMessage>.from(userMessages)
        ..add(
          ChatMessage(
            type: MessageType.text,
            isUser: false,
            message: _geminiErrorMessage(error),
          ),
        );

      emit(state.copyWith(messages: errorMessages, isLoading: false));
    }
  }

  void receiveMessage(String text) {
    if (text.trim().isEmpty) return;

    final updatedMessages = List<ChatMessage>.from(state.messages)
      ..add(
        ChatMessage(
          type: MessageType.text,
          isUser: false,
          message: text.trim(),
        ),
      );

    emit(state.copyWith(messages: updatedMessages));
  }

  void clearChat() {
    emit(state.copyWith(messages: []));
  }

  bool _isMealDetailsRequest(String prompt) {
    final p = prompt.toLowerCase();
    return p.contains('detail') ||
        p.contains('view details') ||
        p.contains('more info') ||
        p.contains('more details');
  }

  MealAnalysis? _findLastMealAnalysis(List<ChatMessage> messages) {
    for (final message in messages.reversed) {
      if (message.type == MessageType.meal && message.mealAnalysis != null) {
        return message.mealAnalysis;
      }
    }
    return null;
  }

  String _buildPromptWithMealContext(String prompt, MealAnalysis? lastMeal) {
    final p = prompt.toLowerCase();
    final mentionsNutrition =
        p.contains('protein') ||
        p.contains('carb') ||
        p.contains('calor') ||
        p.contains('fat') ||
        p.contains('nutrition');

    if (!mentionsNutrition || lastMeal == null) return prompt;

    return '''
Last analyzed meal context:
Name: ${lastMeal.name}
Summary: ${lastMeal.summary}
Calories: ${lastMeal.calories} kcal
Protein: ${lastMeal.protein} g
Carbs: ${lastMeal.carbs} g
Fat: ${lastMeal.fat} g
Health score: ${lastMeal.healthScore}/10

User question: $prompt''';
  }

  String _buildPromptWithPlan(String prompt, NutritionPlan? plan) {
    if (plan == null) return prompt;
    return '''
User nutrition plan context (use as guidance, not medical advice):
Goal: ${plan.goal.name}
Daily target: ${plan.calories} kcal
Protein: ${plan.protein} g; carbs: ${plan.carbs} g; fat: ${plan.fat} g

User question: $prompt''';
  }

  @override
  Future<void> close() async {
    await _authSubscription?.cancel();
    await super.close();
  }

  String _geminiErrorMessage(Object error) {
    final message = error.toString();

    final lowerMessage = message.toLowerCase();
    if (lowerMessage.contains('app check') ||
        lowerMessage.contains('appcheck') ||
        lowerMessage.contains('app_check') ||
        lowerMessage.contains('attestation')) {
      return 'Request rejected by Firebase App Check. Verify your App Check setup and debug token.';
    }

    if (lowerMessage.contains('gemini is busy') ||
        lowerMessage.contains('overloaded')) {
      return 'Gemini is busy right now. Please wait a moment and try again.';
    }

    if (lowerMessage.contains('connection to gemini was interrupted') ||
        lowerMessage.contains('connection closed') ||
        lowerMessage.contains('clientexception') ||
        lowerMessage.contains('socketexception') ||
        lowerMessage.contains('timeoutexception')) {
      return 'Connection to Gemini was interrupted. Check your internet connection and try again.';
    }

    if (message.contains('not found') || message.contains('404')) {
      return 'Gemini model is not available for this Firebase project. Try another Gemini model or check your Firebase AI Logic setup.';
    }

    return 'The nutrition assistant is unavailable. Please try again.';
  }
}
