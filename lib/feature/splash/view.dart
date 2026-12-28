import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:health_care_app/core/helper/app_colors.dart';
import 'package:health_care_app/core/helper/app_motion.dart';
import 'package:health_care_app/core/helper/app_text.dart';
import 'package:health_care_app/feature/Screens/navigation/view.dart';
import 'package:health_care_app/feature/auth/sign_in/view.dart';
import 'package:health_care_app/feature/widget/app_logo.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.initializeFirebase});

  final Future<void> Function() initializeFirebase;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  /// Briefly hold the brand while Firebase starts in the background.
  static const Duration _minimumBrandDisplay = Duration(milliseconds: 350);

  bool _isInitializing = true;
  bool _hasInitializationError = false;

  @override
  void initState() {
    super.initState();
    _initializeAndNavigate();
  }

  Future<void> _initializeAndNavigate() async {
    final stopwatch = Stopwatch()..start();
    setState(() {
      _isInitializing = true;
      _hasInitializationError = false;
    });

    try {
      await widget.initializeFirebase();

      final remainingDisplayTime = _minimumBrandDisplay - stopwatch.elapsed;
      if (remainingDisplayTime > Duration.zero) {
        await Future<void>.delayed(remainingDisplayTime);
      }

      if (!mounted) return;

      final user = FirebaseAuth.instance.currentUser;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) =>
              user != null ? const NavigationScreen() : const SignInScreen(),
        ),
      );
    } catch (error) {
      final remainingDisplayTime = _minimumBrandDisplay - stopwatch.elapsed;
      if (remainingDisplayTime > Duration.zero) {
        await Future<void>.delayed(remainingDisplayTime);
      }

      if (!mounted) return;
      setState(() {
        _isInitializing = false;
        _hasInitializationError = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.primary, AppColors.smallfont],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              Positioned(
                top: -60,
                right: -40,
                child: Container(
                  width: 220,
                  height: 220,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.lightGreen.withValues(alpha: 0.08),
                  ),
                ),
              ),
              Positioned(
                bottom: -80,
                left: -50,
                child: Container(
                  width: 260,
                  height: 260,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.tertiary.withValues(alpha: 0.07),
                  ),
                ),
              ),

              /// Center Brand Lockup
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      StaggeredFadeRise(
                        index: 0,
                        child: const AppLogo(size: 112),
                      ),

                      const SizedBox(height: 28),

                      /// App Name
                      StaggeredFadeRise(
                        index: 1,
                        child: Text(
                          "NutriMind AI",
                          textAlign: TextAlign.center,
                          style: AppTextStyles.headlineLarge.copyWith(
                            color: AppColors.white,
                            fontSize: 38,
                            letterSpacing: -0.6,
                            height: 1.15,
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      /// Subtitle
                      StaggeredFadeRise(
                        index: 2,
                        child: Text(
                          'splashSubtitle'.tr(),
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.tertiary.withValues(alpha: 0.9),
                            fontWeight: FontWeight.w400,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),

                      const SizedBox(height: 52),

                      if (_hasInitializationError) ...[
                        Text(
                          'startupFailure'.tr(),
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppColors.white),
                        ),
                        const SizedBox(height: 16),
                        FilledButton(
                          onPressed: _isInitializing
                              ? null
                              : _initializeAndNavigate,
                          child: Text('tryAgain'.tr()),
                        ),
                      ] else ...[
                        StaggeredFadeRise(
                          index: 3,
                          child: Semantics(
                            label: 'loading'.tr(),
                            child: LoadingAnimationWidget.staggeredDotsWave(
                              color: AppColors.lightGreen,
                              size: 40,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
