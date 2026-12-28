import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:health_care_app/core/helper/app_startup.dart';

void main() {
  test(
    'does not launch the widget tree before Firebase initialization',
    () async {
      final initialization = Completer<void>();
      var launchCalled = false;
      final startup = runAfterFirebaseInitialization(
        initializeFirebase: () => initialization.future,
        launchApp: () => launchCalled = true,
        onError: (_, _) => fail('Firebase initialization should succeed'),
      );

      expect(launchCalled, isFalse);
      initialization.complete();
      await startup;

      expect(launchCalled, isTrue);
    },
  );

  test('launches the retry UI if Firebase initialization fails', () async {
    var launchCalled = false;
    Object? reportedError;
    await runAfterFirebaseInitialization(
      initializeFirebase: () async => throw StateError('Firebase unavailable'),
      launchApp: () => launchCalled = true,
      onError: (error, _) => reportedError = error,
    );

    expect(reportedError, isA<StateError>());
    expect(launchCalled, isTrue);
  });
}
