import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_care_app/feature/Screens/chat/view.dart';
import 'package:health_care_app/feature/Screens/chat/cubit/chat_cubit.dart';
import 'package:health_care_app/feature/Screens/chat/data/repository/chat_repository.dart';
import 'package:health_care_app/models/chat_message.dart';

class FakeChatRepository extends ChatRepository {
  @override
  Future<String> send(
    String prompt, {
    List<ChatMessage> history = const [],
  }) async {
    return 'Gemini says: choose grilled salmon with salad.';
  }
}

void main() {
  testWidgets('chat starts with welcome and receives AI text messages', (
    WidgetTester tester,
  ) async {
    final chatCubit = ChatCubit(chatRepository: FakeChatRepository());
    addTearDown(chatCubit.close);

    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const [Locale('en'), Locale('ar')],
        path: 'assets/translations',
        fallbackLocale: const Locale('en'),
        startLocale: const Locale('en'),
        child: Builder(
          builder: (context) => BlocProvider.value(
            value: chatCubit,
            child: MaterialApp(
              locale: context.locale,
              supportedLocales: context.supportedLocales,
              localizationsDelegates: context.localizationDelegates,
              home: const ChatScreen(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Hi there\nWhat would you like to eat today?'),
      findsOneWidget,
    );
    expect(find.text('Grilled Chicken Bowl'), findsNothing);

    await tester.enterText(find.byType(TextField), 'I need a healthy dinner.');
    await tester.tap(find.byIcon(Icons.arrow_upward_rounded));
    await tester.pumpAndSettle();

    expect(
      chatCubit.state.messages[chatCubit.state.messages.length - 2].message,
      'I need a healthy dinner.',
    );
    expect(
      chatCubit.state.messages.last.message,
      'Gemini says: choose grilled salmon with salad.',
    );
  });
}
