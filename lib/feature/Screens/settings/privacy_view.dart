import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:health_care_app/core/helper/app_colors.dart';
import 'package:health_care_app/core/helper/app_text.dart';

class PrivacyView extends StatelessWidget {
  const PrivacyView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('privacy'.tr())),
      body: Padding(
        padding: const EdgeInsetsDirectional.all(24),
        child: Card(
          color: AppColors.white,
          child: Padding(
            padding: const EdgeInsetsDirectional.all(20),
            child: Text(
              'privacyBody'.tr(),
              style: AppTextStyles.bodyLarge.copyWith(color: AppColors.black),
            ),
          ),
        ),
      ),
    );
  }
}
