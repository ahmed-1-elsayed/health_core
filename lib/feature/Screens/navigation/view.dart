import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:health_care_app/core/helper/app_colors.dart';
import 'package:health_care_app/core/helper/app_motion.dart';
import 'package:health_care_app/core/helper/app_text.dart';
import 'package:health_care_app/feature/Screens/chat/view.dart';
import 'package:health_care_app/feature/Screens/history/view.dart';
import 'package:health_care_app/feature/Screens/home/view.dart';
import 'package:health_care_app/feature/Screens/settings/view.dart';

class NavigationScreen extends StatefulWidget {
  const NavigationScreen({super.key});

  @override
  State<NavigationScreen> createState() => _NavigationScreenState();
}

class _NavigationScreenState extends State<NavigationScreen> {
  int currentIndex = 0;
  final Set<int> visitedPages = {0};

  void changePage(int index) {
    setState(() {
      currentIndex = index;
      visitedPages.add(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: IndexedStack(
        index: currentIndex,
        children: [
          if (visitedPages.contains(0))
            HomeScreen(onNavigate: changePage)
          else
            const SizedBox.shrink(),
          if (visitedPages.contains(1))
            const ChatScreen()
          else
            const SizedBox.shrink(),
          if (visitedPages.contains(2))
            const HistoryScreen()
          else
            const SizedBox.shrink(),
          if (visitedPages.contains(3))
            const SettingsScreen()
          else
            const SizedBox.shrink(),
        ],
      ),
      bottomNavigationBar: _KeyboardAwareNavigationBar(
        child: SafeArea(
          minimum: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Container(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(28),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.shadow,
                  blurRadius: 20,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildNavItem(icon: Icons.home, title: "home".tr(), index: 0),
                _buildNavItem(icon: Icons.chat, title: "chat".tr(), index: 1),
                _buildNavItem(
                  icon: Icons.history,
                  title: "history".tr(),
                  index: 2,
                ),
                _buildNavItem(
                  icon: Icons.settings_outlined,
                  title: "settings".tr(),
                  index: 3,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String title,
    required int index,
  }) {
    final selected = currentIndex == index;
    final reduceMotion = AppMotion.shouldReduceMotion(context);

    return Semantics(
      button: true,
      selected: selected,
      label: title,
      child: PressScale(
        child: InkWell(
          onTap: () => changePage(index),
          borderRadius: BorderRadius.circular(24),
          child: AnimatedContainer(
            duration: reduceMotion ? Duration.zero : AppMotion.normal,
            curve: AppMotion.easeOut,
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
            decoration: BoxDecoration(
              color: selected ? AppColors.lightGreen : AppColors.transparent,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  color: selected ? AppColors.primary : AppColors.grey,
                ),
                AnimatedSize(
                  duration: reduceMotion ? Duration.zero : AppMotion.normal,
                  curve: AppMotion.easeOut,
                  child: selected
                      ? Padding(
                          padding: const EdgeInsetsDirectional.only(start: 8),
                          child: Text(title, style: AppTextStyles.navtext),
                        )
                      : const SizedBox(width: 0),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Keeps the navigation shell fixed while the keyboard animates, and moves
/// the floating navigation out of the way when the keyboard is visible.
class _KeyboardAwareNavigationBar extends StatelessWidget {
  const _KeyboardAwareNavigationBar({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final keyboardVisible = MediaQuery.viewInsetsOf(context).bottom > 0;
    final reduceMotion = AppMotion.shouldReduceMotion(context);

    return AnimatedSlide(
      duration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 220),
      curve: AppMotion.easeOut,
      offset: keyboardVisible ? const Offset(0, 1.25) : Offset.zero,
      child: IgnorePointer(
        ignoring: keyboardVisible,
        child: AnimatedOpacity(
          duration: reduceMotion
              ? Duration.zero
              : const Duration(milliseconds: 220),
          curve: AppMotion.easeOut,
          opacity: keyboardVisible ? 0 : 1,
          child: child,
        ),
      ),
    );
  }
}
