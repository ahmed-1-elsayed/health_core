import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:health_care_app/core/helper/app_colors.dart';
import 'package:health_care_app/core/helper/app_motion.dart';
import 'package:health_care_app/core/helper/app_snack_bar.dart';
import 'package:health_care_app/core/helper/app_text.dart';
import 'package:health_care_app/feature/auth/cubit/auth_cubit.dart';
import 'package:health_care_app/feature/auth/cubit/auth_state.dart';
import 'package:health_care_app/feature/auth/sign_in/view.dart';
import 'package:health_care_app/feature/widget/custom_button.dart';
import 'package:health_care_app/feature/widget/custom_text_field.dart';
import 'package:health_care_app/feature/widget/app_logo.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthSuccess) {
          // Shown on the root ScaffoldMessenger before navigating so the
          // success feedback survives the immediate route swap.
          AppSnackBar.show(
            context: context,
            title: 'success'.tr(),
            message: 'accountCreated'.tr(),
            type: ContentType.success,
          );

          if (!context.mounted) return;

          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const SignInScreen()),
            (route) => false,
          );
        }

        if (state is AuthFailure) {
          AppSnackBar.show(
            context: context,
            title: 'error'.tr(),
            message: state.message.tr(),
            type: ContentType.failure,
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.background,
          // Keep the body size stable while the keyboard animates; only the
          // bottom inset wrapper reacts to viewInsets.
          resizeToAvoidBottomInset: false,
          body: SafeArea(
            bottom: false,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final bottomSafe = MediaQuery.viewPaddingOf(context).bottom;
                final minHeight = (constraints.maxHeight - bottomSafe - 48)
                    .clamp(0.0, double.infinity);
                return _KeyboardInsetPadding(
                  child: SingleChildScrollView(
                    padding: EdgeInsetsDirectional.fromSTEB(
                      20,
                      24,
                      20,
                      24 + bottomSafe,
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: minHeight),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          StaggeredFadeRise(
                            index: 0,
                            child: Column(
                              children: [
                                /// Logo
                                const AppLogo(size: 64),
                                const SizedBox(height: 14),

                                /// Lime Accent Brand Chip
                                Container(
                                  padding:
                                      const EdgeInsetsDirectional.symmetric(
                                        horizontal: 14,
                                        vertical: 6,
                                      ),
                                  decoration: BoxDecoration(
                                    color: AppColors.tertiary,
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: AppColors.lightGreen,
                                      width: 1,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 8,
                                        height: 8,
                                        decoration: const BoxDecoration(
                                          color: AppColors.secondary,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        "NutriMind AI",
                                        style: AppTextStyles.labelMedium
                                            .copyWith(
                                              color: AppColors.primary,
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 24),

                          /// Form Card
                          StaggeredFadeRise(
                            index: 1,
                            child: RepaintBoundary(
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsetsDirectional.all(24),
                                decoration: BoxDecoration(
                                  color: AppColors.white,
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(color: AppColors.border),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: AppColors.shadow,
                                      blurRadius: 20,
                                      offset: Offset(0, 8),
                                    ),
                                  ],
                                ),
                                child: Form(
                                  key: _formKey,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      /// Title
                                      Text(
                                        "Create Your\nAccount",
                                        textAlign: TextAlign.center,
                                        style: AppTextStyles.headlineMedium
                                            .copyWith(
                                              color: AppColors.primary,
                                              height: 1.15,
                                            ),
                                      ),

                                      const SizedBox(height: 8),

                                      /// Subtitle
                                      Text(
                                        'startJourney'.tr(),
                                        textAlign: TextAlign.center,
                                        style: AppTextStyles.bodySmall.copyWith(
                                          color: AppColors.grey,
                                        ),
                                      ),

                                      const SizedBox(height: 28),

                                      /// Email
                                      Text(
                                        'emailAddress'.tr(),
                                        style: AppTextStyles.labelMedium
                                            .copyWith(
                                              color: AppColors.hometext,
                                            ),
                                      ),

                                      const SizedBox(height: 8),

                                      CustomTextField(
                                        controller: _emailController,
                                        hintText: "alex@example.com",
                                        prefixIcon: Icons.email_outlined,
                                        keyboardType:
                                            TextInputType.emailAddress,
                                        validator: (value) {
                                          if (value == null ||
                                              value.trim().isEmpty) {
                                            return 'enterEmail'.tr();
                                          }
                                          final emailRegex = RegExp(
                                            r'^[^@]+@[^@]+\.[^@]+$',
                                          );
                                          if (!emailRegex.hasMatch(
                                            value.trim(),
                                          )) {
                                            return 'validEmail'.tr();
                                          }
                                          return null;
                                        },
                                      ),

                                      const SizedBox(height: 20),

                                      /// Password
                                      Text(
                                        'password'.tr(),
                                        style: AppTextStyles.labelMedium
                                            .copyWith(
                                              color: AppColors.hometext,
                                            ),
                                      ),

                                      const SizedBox(height: 8),

                                      CustomTextField(
                                        controller: _passwordController,
                                        hintText: 'password'.tr(),
                                        prefixIcon: Icons.lock_outline,
                                        isPassword: true,
                                        validator: (value) {
                                          final password = value?.trim() ?? '';
                                          if (password.isEmpty) {
                                            return 'enterPassword'.tr();
                                          }
                                          if (password.length < 6) {
                                            return "Password must be at least 6 characters";
                                          }
                                          return null;
                                        },
                                      ),

                                      const SizedBox(height: 20),

                                      /// Confirm Password
                                      Text(
                                        'confirmPassword'.tr(),
                                        style: AppTextStyles.labelMedium
                                            .copyWith(
                                              color: AppColors.hometext,
                                            ),
                                      ),

                                      const SizedBox(height: 8),

                                      CustomTextField(
                                        controller: _confirmPasswordController,
                                        hintText: 'confirmPassword'.tr(),
                                        prefixIcon: Icons.lock_outline,
                                        isPassword: true,
                                        validator: (value) {
                                          final confirmation =
                                              value?.trim() ?? '';
                                          if (confirmation.isEmpty) {
                                            return 'enterConfirmPassword'.tr();
                                          }
                                          if (confirmation !=
                                              _passwordController.text.trim()) {
                                            return 'passwordsMismatch'.tr();
                                          }
                                          return null;
                                        },
                                      ),

                                      const SizedBox(height: 28),

                                      /// Create Account Button
                                      CustomButton(
                                        text: 'createAccount'.tr(),
                                        icon: Icons.arrow_forward,
                                        isLoading: state is AuthLoading,
                                        onPressed: () {
                                          if (_formKey.currentState!
                                              .validate()) {
                                            context.read<AuthCubit>().signUp(
                                              email: _emailController.text
                                                  .trim(),
                                              password: _passwordController.text
                                                  .trim(),
                                            );
                                          }
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 24),

                          /// Sign In Link
                          StaggeredFadeRise(
                            index: 2,
                            child: Wrap(
                              alignment: WrapAlignment.center,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  'alreadyAccount'.tr(),
                                  style: AppTextStyles.bodySmall.copyWith(
                                    color: AppColors.grey,
                                  ),
                                ),
                                InkWell(
                                  borderRadius: BorderRadius.circular(8),
                                  onTap: () {
                                    Navigator.pushReplacement(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => const SignInScreen(),
                                      ),
                                    );
                                  },
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      minWidth: 48,
                                      minHeight: 48,
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                      ),
                                      child: Center(
                                        widthFactor: 1,
                                        heightFactor: 1,
                                        child: Text(
                                          'login'.tr(),
                                          style: AppTextStyles.link.copyWith(
                                            color: AppColors.primary,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

/// Insets its child by the keyboard height without rebuilding the rest of the
/// screen, keeping the form layout stable while the keyboard animates.
class _KeyboardInsetPadding extends StatelessWidget {
  const _KeyboardInsetPadding({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: child,
    );
  }
}
