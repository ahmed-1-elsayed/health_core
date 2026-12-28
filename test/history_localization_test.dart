import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:health_care_app/feature/Screens/chat/data/repository/meal_repository.dart';
import 'package:health_care_app/feature/Screens/history/cubit/history_cubit.dart';
import 'package:health_care_app/feature/Screens/history/view.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/shared_preferences'),
          (call) async => switch (call.method) {
            'getAll' => <String, Object>{},
            _ => true,
          },
        );
    await EasyLocalization.ensureInitialized();
  });

  testWidgets(
    'empty History refreshes its translated text when locale changes',
    (tester) async {
      final cubit = HistoryCubit(
        repository: MealRepository.forTesting(userIdProvider: () => null),
      );
      addTearDown(cubit.close);

      await tester.pumpWidget(
        EasyLocalization(
          supportedLocales: const [Locale('en'), Locale('ar')],
          path: 'assets/translations',
          fallbackLocale: const Locale('en'),
          startLocale: const Locale('en'),
          child: Builder(
            builder: (context) => MaterialApp(
              locale: context.locale,
              supportedLocales: context.supportedLocales,
              localizationsDelegates: [
                ...context.localizationDelegates,
                ...GlobalMaterialLocalizations.delegates,
              ],
              home: BlocProvider.value(
                value: cubit,
                child: const HistoryScreen(),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('No meals analyzed yet'), findsOneWidget);

      await tester
          .element(find.byType(HistoryScreen))
          .setLocale(const Locale('ar'));
      await tester.pumpAndSettle();

      expect(find.text('لم يتم تحليل وجبات بعد'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
