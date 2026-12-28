typedef AppStartupAction = Future<void> Function();
typedef AppLaunchAction = void Function();
typedef AppStartupErrorHandler =
    void Function(Object error, StackTrace stackTrace);

/// Waits for local Firebase initialization before the widget tree can create
/// Cubits or repositories that access FirebaseAuth.
///
/// If initialization fails, the app still launches so its splash screen can
/// present the retry flow instead of leaving the user with a native blank page.
Future<void> runAfterFirebaseInitialization({
  required AppStartupAction initializeFirebase,
  required AppLaunchAction launchApp,
  required AppStartupErrorHandler onError,
}) async {
  try {
    await initializeFirebase();
  } catch (error, stackTrace) {
    onError(error, stackTrace);
  }

  launchApp();
}
