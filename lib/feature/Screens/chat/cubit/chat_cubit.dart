import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:health_care_app/feature/Screens/chat/cubit/chat_state.dart';
import 'package:health_care_app/feature/Screens/chat/data/repository/meal_repository.dart';
import 'package:health_care_app/models/chat_message.dart';
import 'package:health_care_app/feature/Screens/chat/data/repository/chat_repository.dart';

class ChatCubit extends Cubit<ChatState> {
  final ChatRepository _chatRepository;

  ChatCubit({ChatRepository? chatRepository})
    : _chatRepository = chatRepository ?? ChatRepository(),
      super(
        const ChatState(
          messages: [
            ChatMessage(
              type: MessageType.text,
              isUser: false,
              message: 'Hi Ahmed\nWhat would you like to eat today?',
            ),
          ],
        ),
      );

  Future<void> sendMessage(String text) async {
    final prompt = text.trim();

    if (prompt.isEmpty || state.isLoading) return;

    final userMessages = List<ChatMessage>.from(state.messages)
      ..add(ChatMessage(type: MessageType.text, isUser: true, message: prompt));

    emit(state.copyWith(messages: userMessages, isLoading: true));

    try {
      // If the user is asking for details about the last meal card we already showed,
      // return the same MealCard widget as the AI response instead of calling the API.
      final lastAi = state.messages.reversed.firstWhere(
        (m) => !m.isUser,
        orElse: () =>
            ChatMessage(type: MessageType.text, isUser: false, message: ''),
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

      final response = await _chatRepository.send(prompt);

      final aiMessages = List<ChatMessage>.from(userMessages)
        ..add(
          ChatMessage(type: MessageType.text, isUser: false, message: response),
        );

      emit(state.copyWith(messages: aiMessages, isLoading: false));
    } catch (error, stackTrace) {
      debugPrint('Gemini error: $error');
      debugPrintStack(stackTrace: stackTrace);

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
      final response = await _chatRepository.analyzeFoodImage(image: image);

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
        p.contains('more details') ||
        p.contains('nutrition') ||
        p.contains('calor') ||
        p.contains('protein') ||
        p.contains('carb') ||
        p.contains('fat');
  }

  String _geminiErrorMessage(Object error) {
    final message = error.toString();

    if (message.contains('Missing Gemini API key')) {
      return 'Gemini API key is missing. Run the app with --dart-define=GEMINI_API_KEY=your_key.';
    }

    if (message.contains('API key not valid') ||
        message.contains('API_KEY_INVALID')) {
      return 'Your Gemini API key is not valid. Create a new key in Google AI Studio and run the app again.';
    }

    if (message.contains('not found') || message.contains('404')) {
      return 'Gemini model is not available for this API key. Try another Gemini model or check your Google AI Studio access.';
    }

    final cleanMessage = message.replaceFirst('Exception: ', '');
    return 'Gemini error: $cleanMessage';
  }
}
