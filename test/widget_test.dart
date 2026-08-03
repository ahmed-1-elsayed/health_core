import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_care_app/feature/Screens/chat/view.dart';
import 'package:health_care_app/feature/Screens/chat/cubit/chat_cubit.dart';
import 'package:health_care_app/feature/Screens/chat/data/repository/chat_repository.dart';

class FakeChatRepository extends ChatRepository {
  @override
  Future<String> send(String prompt) async {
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
      BlocProvider.value(
        value: chatCubit,
        child: const MaterialApp(home: ChatScreen()),
      ),
    );

    expect(
      find.text('Hi Ahmed\nWhat would you like to eat today?'),
      findsOneWidget,
    );
    expect(find.text('Grilled Chicken Bowl'), findsNothing);

    await tester.enterText(find.byType(TextField), 'I need a healthy dinner.');
    await tester.tap(find.byIcon(Icons.send_rounded));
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
