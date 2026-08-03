import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:health_care_app/core/helper/app_colors.dart';
import 'package:health_care_app/core/helper/app_text.dart';
import 'package:health_care_app/feature/Screens/navigation/view.dart';
import 'package:health_care_app/feature/auth/sign_in/view.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToNextScreen();
  }

  Future<void> _navigateToNextScreen() async {
    await Future.delayed(const Duration(seconds: 3));

    if (!mounted) return;

    final user = FirebaseAuth.instance.currentUser;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) =>
            user != null ? const NavigationScreen() : const SignInScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.tertiary,
      body: SafeArea(
        child: Stack(
          children: [
            /// Top Decoration
            Positioned(
              top: 37,
              left: 37,
              child: Image.asset("assets/images/top.png", width: 135),
            ),

            /// Bottom Decoration
            Positioned(
              bottom: 37,
              right: 37,
              child: Opacity(
                opacity: .2,
                child: Image.asset("assets/images/SVG.png", width: 135),
              ),
            ),

            /// Center Content
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    /// App Name
                    Text(
                      "NutriMind AI",
                      textAlign: TextAlign.center,
                      style: AppTextStyles.headlineLarge.copyWith(
                        color: AppColors.primary,
                        fontSize: 42,
                      ),
                    ),

                    const SizedBox(height: 12),

                    /// Subtitle
                    Text(
                      "Your AI Nutrition Assistant",
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.smallfont,
                      ),
                    ),

                    const SizedBox(height: 55),

                    /// Loading Animation
                    LoadingAnimationWidget.staggeredDotsWave(
                      color: AppColors.primary,
                      size: 42,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
