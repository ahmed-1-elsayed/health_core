import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:health_care_app/core/helper/app_colors.dart';
import 'package:health_care_app/core/helper/app_snack_bar.dart';
import 'package:health_care_app/core/helper/app_text.dart';
import 'package:health_care_app/feature/Screens/navigation/view.dart';
import 'package:health_care_app/feature/auth/cubit/auth_cubit.dart';
import 'package:health_care_app/feature/auth/cubit/auth_state.dart';
import 'package:health_care_app/feature/auth/sign_up/view.dart';
import 'package:health_care_app/feature/widget/custom_button.dart';
import 'package:health_care_app/feature/widget/custom_text_field.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _formKey = GlobalKey<FormState>();

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthSuccess) {
          AppSnackBar.show(
            context: context,
            title: 'Success',
            message: 'Login successful.',
            type: ContentType.success,
          );

          Future.delayed(const Duration(seconds: 1), () {
            if (!context.mounted) return;

            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const NavigationScreen()),
              (route) => false,
            );
          });
        }

        if (state is AuthFailure) {
          AppSnackBar.show(
            context: context,
            title: 'Error',
            message: state.message,
            type: ContentType.failure,
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.white,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    const SizedBox(height: 40),

                    /// Logo
                    Image.asset(
                      'assets/images/Background+Shadow.png',
                      width: 70,
                      height: 70,
                    ),

                    const SizedBox(height: 24),

                    /// Title
                    Text(
                      "Welcome\nBack",
                      textAlign: TextAlign.center,
                      style: AppTextStyles.headlineMedium.copyWith(
                        color: AppColors.primary,
                        height: 1.1,
                      ),
                    ),

                    const SizedBox(height: 12),

                    /// Subtitle
                    Text(
                      "Continue your healthy journey.",
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.grey,
                      ),
                    ),

                    const SizedBox(height: 56),

                    /// Email
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Email Address",
                        style: AppTextStyles.bodyLarge,
                      ),
                    ),

                    const SizedBox(height: 12),

                    CustomTextField(
                      controller: emailController,
                      hintText: "alex@example.com",
                      prefixIcon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return "Please enter your email";
                        }

                        final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+$');

                        if (!emailRegex.hasMatch(value.trim())) {
                          return "Please enter a valid email";
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 24),

                    /// Password
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text("Password", style: AppTextStyles.bodyLarge),
                    ),

                    const SizedBox(height: 12),

                    CustomTextField(
                      controller: passwordController,
                      hintText: "Password",
                      prefixIcon: Icons.lock_outline,
                      isPassword: true,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return "Please enter your password";
                        }

                        return null;
                      },
                    ),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () {
                            // Forgot Password
                          },
                          child: Text(
                            "Forgot Password?",
                            style: AppTextStyles.link,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 40),

                    /// Login Button
                    CustomButton(
                      text: "Login",
                      icon: Icons.arrow_forward,
                      isLoading: state is AuthLoading,
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          context.read<AuthCubit>().signIn(
                            email: emailController.text.trim(),
                            password: passwordController.text.trim(),
                          );
                        }
                      },
                    ),

                    const SizedBox(height: 40),

                    /// Sign Up
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Don't have an account? ",
                          style: AppTextStyles.bodyMedium,
                        ),
                        GestureDetector(
                          onTap: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const SignUpScreen(),
                              ),
                            );
                          },
                          child: Text("Sign Up", style: AppTextStyles.link),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
