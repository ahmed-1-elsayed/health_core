import 'dart:async';

import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:health_care_app/feature/Screens/home/cubit/home_cubit.dart';
import 'package:health_care_app/feature/Screens/home/cubit/tracking_cubit.dart';
import 'package:health_care_app/feature/Screens/history/cubit/history_cubit.dart';
import 'package:health_care_app/feature/auth/cubit/auth_cubit.dart';
import 'package:health_care_app/feature/Screens/chat/cubit/chat_cubit.dart';
import 'package:health_care_app/feature/splash/view.dart';
import 'package:health_care_app/firebase_options.dart';
import 'package:health_care_app/core/helper/app_colors.dart';
import 'package:health_care_app/core/helper/app_text.dart';
import 'package:health_care_app/core/helper/app_startup.dart';

bool _appCheckActivationStarted = false;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();

  await runAfterFirebaseInitialization(
    initializeFirebase: _initializeFirebase,
    launchApp: () => runApp(
      EasyLocalization(
        supportedLocales: const [Locale('en'), Locale('ar')],
        path: 'assets/translations',
        fallbackLocale: const Locale('en'),
        saveLocale: true,
        child: MyApp(initializeFirebase: _initializeFirebase),
      ),
    ),
    onError: (error, stackTrace) {
      debugPrint('Firebase initialization failed: $error');
      debugPrintStack(stackTrace: stackTrace);
    },
  );
}

Future<void> _initializeFirebase() async {
  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }

  // App Check is a network-backed service. It must not block local app startup.
  if (!_appCheckActivationStarted) {
    _appCheckActivationStarted = true;
    unawaited(_activateAppCheck());
  }
}

Future<void> _activateAppCheck() async {
  try {
    await FirebaseAppCheck.instance.activate(
      providerAndroid: kDebugMode
          ? const AndroidDebugProvider()
          : const AndroidPlayIntegrityProvider(),
      providerApple: kDebugMode
          ? const AppleDebugProvider()
          : const AppleDeviceCheckProvider(),
    );
    await FirebaseAppCheck.instance.setTokenAutoRefreshEnabled(true);
  } catch (error) {
    debugPrint('App Check activation failed: $error');
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.initializeFirebase});

  final Future<void> Function() initializeFirebase;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthCubit()),
        BlocProvider(create: (_) => ChatCubit()),
        BlocProvider(create: (_) => HomeCubit()),
        BlocProvider(create: (_) => TrackingCubit()),
        BlocProvider(create: (_) => HistoryCubit()),
      ],
      child: MaterialApp(
        localizationsDelegates: [
          ...context.localizationDelegates,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: context.supportedLocales,
        locale: context.locale,
        title: 'NutriMind AI',
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
          scaffoldBackgroundColor: AppColors.background,
          appBarTheme: const AppBarTheme(
            backgroundColor: AppColors.transparent,
            surfaceTintColor: AppColors.transparent,
            elevation: 0,
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: AppColors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppColors.primary),
            ),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.white,
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              textStyle: AppTextStyles.labelLarge,
            ),
          ),
        ),
        home: SplashScreen(initializeFirebase: initializeFirebase),
      ),
    );
  }
}
