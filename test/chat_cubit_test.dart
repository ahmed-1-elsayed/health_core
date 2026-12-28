import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:health_care_app/feature/Screens/chat/cubit/chat_cubit.dart';
import 'package:health_care_app/feature/Screens/chat/data/repository/chat_repository.dart';
import 'package:health_care_app/models/chat_message.dart';
import 'package:health_care_app/models/meal_analysis.dart';

class _FakeChatRepository extends ChatRepository {
  _FakeChatRepository({
    this.response = 'Fake AI answer',
    this.error,
    this.sendCompleter,
    this.analyzeCompleter,
  });

  final String response;
  final Object? error;
  final Completer<String>? sendCompleter;
  final Completer<MealAnalysis>? analyzeCompleter;
  final List<String> prompts = [];
  final List<List<ChatMessage>> histories = [];

  int get sendCalls => prompts.length;

  @override
  Future<String> send(
    String prompt, {
    List<ChatMessage> history = const [],
  }) async {
    prompts.add(prompt);
    histories.add(history);
    if (error != null) {
      throw error!;
    }
    if (sendCompleter != null) {
      return sendCompleter!.future;
    }
    return response;
  }

  @override
  Future<MealAnalysis> analyzeFoodImage({
    required File image,
    String? prompt,
  }) async {
    if (analyzeCompleter != null) {
      return analyzeCompleter!.future;
    }
    throw UnimplementedError('not used in these tests');
  }
}

Future<void> _pumpEvents() async {
  await Future<void>.delayed(Duration.zero);
  await Future<void>.delayed(Duration.zero);
}

void main() {
  group('ChatCubit', () {
    test(
      'nutrition question is sent to the AI repository and reply added',
      () async {
        final repo = _FakeChatRepository(
          response: 'Chicken has about 31g protein per 100g.',
        );
        final cubit = ChatCubit(
          chatRepository: repo,
          userIdChanges: const Stream<String?>.empty(),
        );
        addTearDown(cubit.close);

        await cubit.sendMessage(
          'How much protein and calories are in chicken?',
        );

        expect(repo.sendCalls, 1);
        // No analyzed meal in history, so the prompt goes through unchanged.
        expect(
          repo.prompts.single,
          'How much protein and calories are in chicken?',
        );
        expect(repo.histories.single.length, 1); // initial greeting only

        expect(cubit.state.isLoading, isFalse);
        expect(cubit.state.messages.length, 3); // greeting + user + AI
        expect(cubit.state.messages[1].isUser, isTrue);
        expect(
          cubit.state.messages[1].message,
          'How much protein and calories are in chicken?',
        );
        expect(cubit.state.messages.last.isUser, isFalse);
        expect(cubit.state.messages.last.type, MessageType.text);
        expect(
          cubit.state.messages.last.message,
          'Chicken has about 31g protein per 100g.',
        );
      },
    );

    test('chat history is cleared when the signed-in user changes', () async {
      final userChanges = StreamController<String?>();
      addTearDown(userChanges.close);
      final cubit = ChatCubit(
        chatRepository: _FakeChatRepository(),
        userIdChanges: userChanges.stream,
      );
      addTearDown(cubit.close);

      userChanges.add('user-a');
      await _pumpEvents();

      await cubit.sendMessage('What should I eat for lunch?');
      expect(cubit.state.messages.length, 3); // greeting + user + AI

      // Same user re-emitted: history is kept.
      userChanges.add('user-a');
      await _pumpEvents();
      expect(cubit.state.messages.length, 3);

      // Different user: history resets to the greeting only.
      userChanges.add('user-b');
      await _pumpEvents();

      expect(cubit.state.isLoading, isFalse);
      expect(cubit.state.messages.length, 1);
      expect(cubit.state.messages.single.isUser, isFalse);
      expect(
        cubit.state.messages.single.message,
        contains('What would you like'),
      );

      // Signing out (null) after that also resets / stays reset.
      await cubit.sendMessage('Hello again');
      userChanges.add(null);
      await _pumpEvents();
      expect(cubit.state.messages.length, 1);
    });

    test('text reply arriving after user switch is discarded', () async {
      final userChanges = StreamController<String?>();
      addTearDown(userChanges.close);
      final completer = Completer<String>();
      final cubit = ChatCubit(
        chatRepository: _FakeChatRepository(sendCompleter: completer),
        userIdChanges: userChanges.stream,
      );
      addTearDown(cubit.close);

      userChanges.add('user-a');
      await _pumpEvents();

      final pending = cubit.sendMessage('Question from user A');
      expect(cubit.state.isLoading, isTrue);

      userChanges.add('user-b');
      await _pumpEvents();
      expect(cubit.state.messages.length, 1);
      expect(cubit.state.isLoading, isFalse);

      completer.complete('Stale reply for user A');
      await pending;

      expect(cubit.state.messages.length, 1);
      expect(cubit.state.isLoading, isFalse);
      expect(cubit.state.messages.single.isUser, isFalse);
    });

    test(
      'image reply arriving after user switch is discarded and not saved',
      () async {
        final userChanges = StreamController<String?>();
        addTearDown(userChanges.close);
        final completer = Completer<MealAnalysis>();
        final cubit = ChatCubit(
          chatRepository: _FakeChatRepository(analyzeCompleter: completer),
          userIdChanges: userChanges.stream,
        );
        addTearDown(cubit.close);

        userChanges.add('user-a');
        await _pumpEvents();

        final pending = cubit.analyzeFoodImage(File('fake_meal.jpg'));
        expect(cubit.state.isLoading, isTrue);

        userChanges.add('user-b');
        await _pumpEvents();
        expect(cubit.state.messages.length, 1);
        expect(cubit.state.isLoading, isFalse);

        completer.complete(
          const MealAnalysis(
            name: 'Pasta',
            calories: 500,
            protein: 20,
            carbs: 60,
            fat: 15,
            healthScore: 7,
            summary: 'Pasta meal',
          ),
        );
        await pending;

        expect(cubit.state.messages.length, 1);
        expect(cubit.state.isLoading, isFalse);
      },
    );

    test('text reply completing after close does not throw', () async {
      final completer = Completer<String>();
      final cubit = ChatCubit(
        chatRepository: _FakeChatRepository(sendCompleter: completer),
        userIdChanges: const Stream<String?>.empty(),
      );

      final pending = cubit.sendMessage('Question before close');
      await cubit.close();

      completer.complete('Reply after close');
      await pending;
    });

    test('App Check attestation error is shown as setup guidance', () async {
      final repo = _FakeChatRepository(
        error: Exception(
          '[firebase_app_check/unknown] Error returned from API. '
          'code: 403 body: App attestation failed.',
        ),
      );
      final cubit = ChatCubit(
        chatRepository: repo,
        userIdChanges: const Stream<String?>.empty(),
      );
      addTearDown(cubit.close);

      await cubit.sendMessage('Give me one healthy breakfast idea');

      expect(cubit.state.isLoading, isFalse);
      expect(cubit.state.messages.last.message, contains('Firebase App Check'));
      expect(
        cubit.state.messages.last.message,
        isNot(contains('firebase_app_check/unknown')),
      );
    });

    test('network interruption is shown as a friendly message', () async {
      final repo = _FakeChatRepository(
        error: Exception(
          'ClientException: Connection closed before full header was received',
        ),
      );
      final cubit = ChatCubit(
        chatRepository: repo,
        userIdChanges: const Stream<String?>.empty(),
      );
      addTearDown(cubit.close);

      await cubit.sendMessage('Give me one healthy breakfast idea');

      expect(cubit.state.isLoading, isFalse);
      expect(
        cubit.state.messages.last.message,
        contains('Connection to Gemini was interrupted'),
      );
      expect(
        cubit.state.messages.last.message,
        isNot(contains('ClientException')),
      );
    });

    test('overloaded Gemini is shown as a friendly busy message', () async {
      final repo = _FakeChatRepository(
        error: Exception('Gemini Developer API is overloaded.'),
      );
      final cubit = ChatCubit(
        chatRepository: repo,
        userIdChanges: const Stream<String?>.empty(),
      );
      addTearDown(cubit.close);

      await cubit.sendMessage('Give me one healthy breakfast idea');

      expect(cubit.state.isLoading, isFalse);
      expect(cubit.state.messages.last.message, contains('Gemini is busy'));
    });
  });
}
