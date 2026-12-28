import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:health_care_app/core/helper/app_colors.dart';
import 'package:health_care_app/core/helper/app_motion.dart';
import 'package:health_care_app/core/helper/app_text.dart';
import 'package:health_care_app/feature/widget/menu_button.dart';

class Header extends StatelessWidget {
  const Header({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.background,
      padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 8),
      child: Row(
        children: [
          const MenuButton(),

          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.eco, color: AppColors.primary, size: 28),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    'NutriMind AI',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.appbar,
                  ),
                ),
              ],
            ),
          ),

          PressScale(
            child: IconButton(
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              onPressed: () {},
              tooltip: 'notifications'.tr(),
              icon: const Icon(
                Icons.notifications_none_rounded,
                size: 28,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
