import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:health_care_app/core/helper/app_colors.dart';
import 'package:health_care_app/core/helper/app_motion.dart';
import 'package:health_care_app/core/helper/app_snack_bar.dart';
import 'package:health_care_app/core/helper/app_text.dart';
import 'package:health_care_app/feature/auth/cubit/auth_cubit.dart';
import 'package:health_care_app/feature/auth/cubit/auth_state.dart';
import 'package:health_care_app/feature/auth/sign_in/view.dart';
import 'package:health_care_app/feature/Screens/plan/view.dart';
import 'package:health_care_app/feature/Screens/home/cubit/tracking_cubit.dart';
import 'package:health_care_app/feature/Screens/chat/data/repository/meal_repository.dart';
import 'package:health_care_app/feature/Screens/reports/weekly_report_view.dart';
import 'package:health_care_app/feature/Screens/settings/privacy_view.dart';
import 'package:health_care_app/core/helper/meal_reminder_service.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  User? get _user {
    try {
      return FirebaseAuth.instance.currentUser;
    } catch (_) {
      return null;
    }
  }

  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  bool _notifications = false;
  bool _mealReminders = false;
  String _units = 'kg / cm';
  String _language = 'en';
  List<MealReminderTime> _reminderTimes = const [
    MealReminderTime(8, 0),
    MealReminderTime(13, 0),
    MealReminderTime(19, 0),
  ];

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    late final List<String?> values;
    try {
      values = await Future.wait([
        _storage.read(key: 'nutri_notifications'),
        _storage.read(key: 'nutri_meal_reminders'),
        _storage.read(key: 'nutri_units'),
        _storage.read(key: 'nutri_language'),
        _storage.read(key: 'meal_time_breakfast'),
        _storage.read(key: 'meal_time_lunch'),
        _storage.read(key: 'meal_time_dinner'),
      ]);
    } catch (_) {
      return;
    }
    if (!mounted) return;
    setState(() {
      _notifications = values[0] == 'true';
      _mealReminders = values[1] == 'true';
      _units = values[2] ?? 'kg / cm';
      _language = values[3] ?? context.locale.languageCode;
      _reminderTimes = [
        MealReminderTime.parse(values[4], const MealReminderTime(8, 0)),
        MealReminderTime.parse(values[5], const MealReminderTime(13, 0)),
        MealReminderTime.parse(values[6], const MealReminderTime(19, 0)),
      ];
    });
  }

  Future<void> _setPreference(String key, String value) =>
      _storage.write(key: key, value: value);

  Future<void> _scheduleReminders(
    bool enabled, {
    bool requestPermission = false,
  }) => MealReminderService.instance.setMealReminders(
    enabled,
    times: _reminderTimes,
    title: 'reminderTitle'.tr(),
    body: 'reminderBody'.tr(),
    requestPermission: requestPermission,
  );

  Future<void> _editReminderTime(int index) async {
    final current = _reminderTimes[index];
    final selected = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current.hour, minute: current.minute),
    );
    if (selected == null || !mounted) return;
    final updated = [..._reminderTimes];
    updated[index] = MealReminderTime(selected.hour, selected.minute);
    setState(() => _reminderTimes = updated);
    final keys = ['meal_time_breakfast', 'meal_time_lunch', 'meal_time_dinner'];
    await _setPreference(keys[index], updated[index].storageValue);
    if (_mealReminders && _notifications) {
      try {
        await _scheduleReminders(true);
      } catch (_) {
        if (!mounted) return;
        AppSnackBar.show(
          context: context,
          title: 'error'.tr(),
          message: 'reminderUnavailable'.tr(),
          type: ContentType.failure,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _user;

    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthFailure) {
          AppSnackBar.show(
            context: context,
            title: 'error'.tr(),
            message: 'accountActionFailed'.tr(),
            type: ContentType.failure,
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text(
            'settings'.tr(),
            style: AppTextStyles.headlineSmall.copyWith(
              color: AppColors.primary,
            ),
          ),
          centerTitle: true,
          backgroundColor: AppColors.background,
          surfaceTintColor: AppColors.transparent,
          iconTheme: const IconThemeData(color: AppColors.primary),
          elevation: 0,
        ),
        body: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 20, 32),
          children: [
            StaggeredFadeRise(index: 0, child: _buildProfileCard(user)),
            const SizedBox(height: 24),
            StaggeredFadeRise(
              index: 1,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle('account'.tr()),
                  _buildCard([
                    _buildTile(
                      icon: Icons.track_changes_rounded,
                      title: 'myPlan'.tr(),
                      subtitle: 'planSubtitle'.tr(),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const MyPlanScreen()),
                      ),
                    ),
                    _divider(),
                    _buildTile(
                      icon: Icons.person_outline_rounded,
                      title: 'editDisplayName'.tr(),
                      onTap: user == null
                          ? null
                          : () => _showEditNameDialog(context, user),
                    ),
                    _divider(),
                    _buildTile(
                      icon: Icons.lock_reset_rounded,
                      title: 'resetPassword'.tr(),
                      subtitle: 'resetSubtitle'.tr(),
                      onTap: (user?.email == null || user!.email!.isEmpty)
                          ? null
                          : () => _sendPasswordResetEmail(context, user.email!),
                    ),
                    _divider(),
                    _buildTile(
                      icon: Icons.password_rounded,
                      title: 'changePassword'.tr(),
                      subtitle: 'changePasswordSubtitle'.tr(),
                      onTap: user?.email == null
                          ? null
                          : () => _changePassword(context, user!),
                    ),
                    _divider(),
                    _buildTile(
                      icon: Icons.delete_forever_outlined,
                      iconColor: AppColors.error,
                      title: 'deleteAccount'.tr(),
                      titleColor: AppColors.error,
                      onTap: user == null
                          ? null
                          : () => _deleteAccount(context, user),
                    ),
                  ]),
                ],
              ),
            ),
            const SizedBox(height: 24),
            StaggeredFadeRise(
              index: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle('preferences'.tr()),
                  _buildCard([
                    SwitchListTile(
                      secondary: const Icon(
                        Icons.notifications_outlined,
                        color: AppColors.primary,
                      ),
                      title: Text('notifications'.tr()),
                      value: _notifications,
                      onChanged: (value) async {
                        if (!value && _mealReminders) {
                          await _scheduleReminders(false);
                          await _setPreference('nutri_meal_reminders', 'false');
                        }
                        if (!mounted) return;
                        setState(() {
                          _notifications = value;
                          if (!value) _mealReminders = false;
                        });
                        await _setPreference('nutri_notifications', '$value');
                      },
                    ),
                    SwitchListTile(
                      secondary: const Icon(
                        Icons.restaurant_outlined,
                        color: AppColors.primary,
                      ),
                      title: Text('mealReminders'.tr()),
                      subtitle: Text('notificationPermissionNote'.tr()),
                      value: _mealReminders,
                      onChanged: (value) async {
                        try {
                          if (value && !_notifications) {
                            throw const MealReminderPermissionException();
                          }
                          await _scheduleReminders(
                            value,
                            requestPermission: value,
                          );
                          await _setPreference(
                            'nutri_meal_reminders',
                            '$value',
                          );
                          if (!context.mounted) return;
                          setState(() => _mealReminders = value);
                        } catch (_) {
                          if (!mounted) return;
                          AppSnackBar.show(
                            context: context,
                            title: 'error'.tr(),
                            message: 'reminderUnavailable'.tr(),
                            type: ContentType.failure,
                          );
                        }
                      },
                    ),
                    for (var index = 0; index < _reminderTimes.length; index++)
                      ListTile(
                        contentPadding: const EdgeInsetsDirectional.only(
                          start: 56,
                          end: 16,
                        ),
                        title: Text(
                          [
                            'breakfast'.tr(),
                            'lunch'.tr(),
                            'dinner'.tr(),
                          ][index],
                        ),
                        trailing: TextButton(
                          onPressed: () => _editReminderTime(index),
                          child: Text(
                            TimeOfDay(
                              hour: _reminderTimes[index].hour,
                              minute: _reminderTimes[index].minute,
                            ).format(context),
                          ),
                        ),
                      ),
                    ListTile(
                      leading: const Icon(
                        Icons.straighten_outlined,
                        color: AppColors.primary,
                      ),
                      title: Text('units'.tr()),
                      trailing: DropdownButton<String>(
                        value: _units,
                        items: const [
                          DropdownMenuItem(
                            value: 'kg / cm',
                            child: Text('kg / cm'),
                          ),
                          DropdownMenuItem(
                            value: 'lb / ft',
                            child: Text('lb / ft'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value == null) return;
                          setState(() => _units = value);
                          _setPreference('nutri_units', value);
                          context.read<TrackingCubit>().updateUnits(value);
                        },
                      ),
                    ),
                    ListTile(
                      leading: const Icon(
                        Icons.language_outlined,
                        color: AppColors.primary,
                      ),
                      title: Text('language'.tr()),
                      trailing: DropdownButton<String>(
                        value: _language,
                        items: [
                          DropdownMenuItem(
                            value: 'en',
                            child: Text('english'.tr()),
                          ),
                          DropdownMenuItem(
                            value: 'ar',
                            child: Text('arabic'.tr()),
                          ),
                        ],
                        onChanged: (value) async {
                          if (value == null) return;
                          await context.setLocale(Locale(value));
                          if (!context.mounted) return;
                          setState(() => _language = value);
                          await _setPreference('nutri_language', value);
                          if (_mealReminders && _notifications) {
                            await _scheduleReminders(true);
                          }
                        },
                      ),
                    ),
                  ]),
                  const SizedBox(height: 24),
                  _buildSectionTitle('about'.tr()),
                  _buildCard([
                    _buildTile(
                      icon: Icons.info_outline_rounded,
                      title: 'appVersion'.tr(),
                      trailing: Container(
                        padding: const EdgeInsetsDirectional.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.tertiary,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '1.0.0',
                          style: AppTextStyles.labelMedium.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                    _divider(),
                    _buildTile(
                      icon: Icons.bar_chart_rounded,
                      title: 'weeklyReport'.tr(),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const WeeklyReportView(),
                        ),
                      ),
                    ),
                    _divider(),
                    _buildTile(
                      icon: Icons.privacy_tip_outlined,
                      title: 'privacy'.tr(),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const PrivacyView()),
                      ),
                    ),
                  ]),
                ],
              ),
            ),
            const SizedBox(height: 24),
            StaggeredFadeRise(
              index: 3,
              child: _buildCard([
                _buildTile(
                  icon: Icons.logout_rounded,
                  iconColor: AppColors.error,
                  iconBackgroundColor: AppColors.error.withValues(alpha: 0.1),
                  title: 'logout'.tr(),
                  titleColor: AppColors.error,
                  trailing: Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.error.withValues(alpha: 0.6),
                  ),
                  onTap: () => _showLogoutDialog(context),
                ),
              ]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileCard(User? user) {
    return _buildCard([
      Padding(
        padding: const EdgeInsetsDirectional.all(20),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: AppColors.tertiary,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.lightGreen, width: 2),
              ),
              child: user?.photoURL == null
                  ? Center(
                      child: Text(
                        _profileInitials(user),
                        style: AppTextStyles.headlineSmall.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                    )
                  : ClipOval(
                      child: Image.network(
                        user!.photoURL!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Center(
                          child: Text(
                            _profileInitials(user),
                            style: AppTextStyles.headlineSmall.copyWith(
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                    ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    (user?.displayName != null &&
                            user!.displayName!.trim().isNotEmpty)
                        ? user.displayName!
                        : 'user'.tr(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.headlineSmall.copyWith(
                      fontSize: 20,
                      color: AppColors.black,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user?.email ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ]);
  }

  String _profileInitials(User? user) {
    final name = user?.displayName?.trim();
    if (name == null || name.isEmpty) return 'user'.tr().characters.first;
    final parts = name.split(RegExp(r'\s+'));
    return parts.take(2).map((part) => part.characters.first).join();
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 8, bottom: 10),
      child: Text(
        title.toUpperCase(),
        style: AppTextStyles.labelSmall.copyWith(
          color: AppColors.hometext,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.0,
        ),
      ),
    );
  }

  Widget _buildCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Material(
          color: AppColors.transparent,
          child: Column(children: children),
        ),
      ),
    );
  }

  Widget _buildTile({
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
    Color iconColor = AppColors.primary,
    Color? iconBackgroundColor,
    Color? titleColor,
    VoidCallback? onTap,
  }) {
    return ListTile(
      minTileHeight: 60,
      contentPadding: const EdgeInsetsDirectional.symmetric(
        horizontal: 16,
        vertical: 6,
      ),
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: iconBackgroundColor ?? AppColors.tertiary,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: iconColor, size: 22),
      ),
      title: Text(
        title,
        style: AppTextStyles.bodyMedium.copyWith(
          color: titleColor ?? AppColors.black,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: subtitle != null
          ? Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                subtitle,
                style: AppTextStyles.bodySmall.copyWith(color: AppColors.grey),
              ),
            )
          : null,
      trailing:
          trailing ??
          (onTap != null
              ? const Icon(Icons.chevron_right_rounded, color: AppColors.grey)
              : null),
      onTap: onTap,
    );
  }

  Widget _divider() {
    return const Divider(
      height: 1,
      indent: 76,
      endIndent: 20,
      color: AppColors.border,
    );
  }

  Future<void> _showEditNameDialog(BuildContext context, User user) async {
    final newName = await showDialog<String>(
      context: context,
      builder: (_) =>
          EditDisplayNameDialog(initialName: user.displayName ?? ''),
    );

    if (newName == null || !context.mounted) return;

    if (newName.isEmpty) {
      AppSnackBar.show(
        context: context,
        title: 'nameRequired'.tr(),
        message: 'nameEmpty'.tr(),
        type: ContentType.warning,
      );
      return;
    }

    try {
      await user.updateDisplayName(newName);
      await user.reload();
      if (!context.mounted) return;
      setState(() {});
      AppSnackBar.show(
        context: context,
        title: 'updated'.tr(),
        message: 'nameUpdated'.tr(),
        type: ContentType.success,
      );
    } on FirebaseAuthException {
      if (!context.mounted) return;
      AppSnackBar.show(
        context: context,
        title: 'error'.tr(),
        message: 'accountActionFailed'.tr(),
        type: ContentType.failure,
      );
    }
  }

  Future<void> _sendPasswordResetEmail(
    BuildContext context,
    String email,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          'resetPassword'.tr(),
          style: AppTextStyles.headlineSmall.copyWith(
            fontSize: 20,
            color: AppColors.primary,
          ),
        ),
        content: Text(
          'resetPrompt'.tr(args: [email]),
          style: AppTextStyles.bodyMedium.copyWith(color: AppColors.hometext),
        ),
        actions: [
          TextButton(
            style: TextButton.styleFrom(
              minimumSize: const Size(44, 44),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(
              'cancel'.tr(),
              style: AppTextStyles.labelMedium.copyWith(
                color: AppColors.hometext,
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.white,
              elevation: 0,
              minimumSize: const Size(44, 44),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              'send'.tr(),
              style: AppTextStyles.labelMedium.copyWith(color: AppColors.white),
            ),
          ),
        ],
      ),
    );

    if (confirm != true || !context.mounted) return;

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      if (!context.mounted) return;
      AppSnackBar.show(
        context: context,
        title: 'emailSent'.tr(),
        message: 'resetSent'.tr(),
        type: ContentType.success,
      );
    } on FirebaseAuthException {
      if (!context.mounted) return;
      AppSnackBar.show(
        context: context,
        title: 'error'.tr(),
        message: 'accountActionFailed'.tr(),
        type: ContentType.failure,
      );
    }
  }

  Future<void> _changePassword(BuildContext context, User user) async {
    final credentials = await showDialog<(String, String)>(
      context: context,
      builder: (_) => const _PasswordChangeDialog(),
    );
    if (credentials == null || !context.mounted) return;
    try {
      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: credentials.$1,
      );
      await user.reauthenticateWithCredential(credential);
      await user.updatePassword(credentials.$2);
      if (!context.mounted) return;
      AppSnackBar.show(
        context: context,
        title: 'updated'.tr(),
        message: 'passwordChanged'.tr(),
        type: ContentType.success,
      );
    } on FirebaseAuthException catch (error) {
      if (!context.mounted) return;
      AppSnackBar.show(
        context: context,
        title: 'error'.tr(),
        message: _authError(error),
        type: ContentType.failure,
      );
    }
  }

  String _authError(FirebaseAuthException error) {
    return switch (error.code) {
      'wrong-password' || 'invalid-credential' => 'reauthenticationFailed'.tr(),
      'weak-password' => 'weakPassword'.tr(),
      'requires-recent-login' => 'reauthenticationRequired'.tr(),
      _ => 'accountActionFailed'.tr(),
    };
  }

  Future<void> _deleteAccount(BuildContext context, User user) async {
    if (user.email == null) {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text('deleteAccount'.tr()),
          content: Text('providerDeleteExplanation'.tr()),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text('ok'.tr()),
            ),
          ],
        ),
      );
      return;
    }
    final password = await showDialog<String>(
      context: context,
      builder: (_) => const _DeleteAccountDialog(),
    );
    if (password == null || !context.mounted) return;
    try {
      await user.reauthenticateWithCredential(
        EmailAuthProvider.credential(email: user.email!, password: password),
      );
      final uid = user.uid;
      await user.delete();
      await MealRepository.instance.clearUserData(uid);
      final accountKeys = [
        'nutrition_plan_$uid',
        'weights_$uid',
        'plan_prompt_dismissed_$uid',
      ];
      final allKeys = await _storage.readAll();
      accountKeys.addAll(
        allKeys.keys.where(
          (key) =>
              key.startsWith('water_${uid}_') ||
              key.startsWith('water_goal_${uid}_'),
        ),
      );
      for (final key in accountKeys) {
        await _storage.delete(key: key);
      }
      await _scheduleReminders(false);
      if (!context.mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const SignInScreen()),
        (_) => false,
      );
    } on FirebaseAuthException catch (error) {
      if (!context.mounted) return;
      AppSnackBar.show(
        context: context,
        title: 'error'.tr(),
        message: _authError(error),
        type: ContentType.failure,
      );
    } catch (_) {
      if (!context.mounted) return;
      AppSnackBar.show(
        context: context,
        title: 'error'.tr(),
        message: 'accountActionFailed'.tr(),
        type: ContentType.failure,
      );
    }
  }

  Future<void> _showLogoutDialog(BuildContext context) async {
    final logout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          'logout'.tr(),
          style: AppTextStyles.headlineSmall.copyWith(
            fontSize: 20,
            color: AppColors.black,
          ),
        ),
        content: Text(
          'confirmLogout'.tr(),
          style: AppTextStyles.bodyMedium.copyWith(color: AppColors.hometext),
        ),
        actions: [
          TextButton(
            style: TextButton.styleFrom(
              minimumSize: const Size(44, 44),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(
              'cancel'.tr(),
              style: AppTextStyles.labelMedium.copyWith(
                color: AppColors.hometext,
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: AppColors.white,
              elevation: 0,
              minimumSize: const Size(44, 44),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              'logout'.tr(),
              style: AppTextStyles.labelMedium.copyWith(color: AppColors.white),
            ),
          ),
        ],
      ),
    );

    if (logout == true && context.mounted) {
      await context.read<AuthCubit>().signOut();
      if (context.mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const SignInScreen()),
          (_) => false,
        );
      }
    }
  }
}

class EditDisplayNameDialog extends StatefulWidget {
  const EditDisplayNameDialog({super.key, required this.initialName});

  final String initialName;

  @override
  State<EditDisplayNameDialog> createState() => _EditDisplayNameDialogState();
}

class _EditDisplayNameDialogState extends State<EditDisplayNameDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Text(
        'editDisplayName'.tr(),
        style: AppTextStyles.headlineSmall.copyWith(
          fontSize: 20,
          color: AppColors.primary,
        ),
      ),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        style: AppTextStyles.input,
        cursorColor: AppColors.primary,
        decoration: InputDecoration(
          hintText: 'enterName'.tr(),
          hintStyle: AppTextStyles.hint.copyWith(color: AppColors.grey),
          filled: true,
          fillColor: AppColors.field,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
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
            borderSide: const BorderSide(
              color: AppColors.secondary,
              width: 1.5,
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          style: TextButton.styleFrom(
            minimumSize: const Size(44, 44),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          onPressed: () => Navigator.pop(context),
          child: Text(
            'cancel'.tr(),
            style: AppTextStyles.labelMedium.copyWith(
              color: AppColors.hometext,
            ),
          ),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.white,
            elevation: 0,
            minimumSize: const Size(44, 44),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          onPressed: () => Navigator.pop(context, _controller.text.trim()),
          child: Text(
            'save'.tr(),
            style: AppTextStyles.labelMedium.copyWith(color: AppColors.white),
          ),
        ),
      ],
    );
  }
}

class _PasswordChangeDialog extends StatefulWidget {
  const _PasswordChangeDialog();

  @override
  State<_PasswordChangeDialog> createState() => _PasswordChangeDialogState();
}

class _PasswordChangeDialogState extends State<_PasswordChangeDialog> {
  final _current = TextEditingController();
  final _next = TextEditingController();

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text('changePassword'.tr()),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextField(
          controller: _current,
          obscureText: true,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(labelText: 'currentPassword'.tr()),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _next,
          obscureText: true,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(labelText: 'newPassword'.tr()),
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text('cancel'.tr()),
      ),
      FilledButton(
        onPressed: _current.text.trim().isEmpty || _next.text.trim().length < 6
            ? null
            : () => Navigator.pop(context, (
                _current.text.trim(),
                _next.text.trim(),
              )),
        child: Text('save'.tr()),
      ),
    ],
  );
}

class _DeleteAccountDialog extends StatefulWidget {
  const _DeleteAccountDialog();

  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  final _password = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text('deleteAccount'.tr()),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('deleteAccountConfirmation'.tr()),
        const SizedBox(height: 12),
        TextField(
          controller: _password,
          obscureText: true,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(labelText: 'currentPassword'.tr()),
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text('cancel'.tr()),
      ),
      TextButton(
        onPressed: _password.text.isEmpty
            ? null
            : () => Navigator.pop(context, _password.text),
        child: Text('deleteAccount'.tr()),
      ),
    ],
  );
}
