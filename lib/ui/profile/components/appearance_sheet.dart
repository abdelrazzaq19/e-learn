import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_colors.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_text_styles.dart';
import 'package:flutter_bloc_template/base/theme/theme_controller.dart';
import 'package:gap/gap.dart';

/// Bottom sheet that lets the user pick System / Light / Dark appearance.
class AppearanceSheet extends StatelessWidget {
  const AppearanceSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => const AppearanceSheet(),
    );
  }

  static const _options = <(AppThemePreference, String, IconData)>[
    (AppThemePreference.system, 'Follow your device settings', Icons.brightness_auto_outlined),
    (AppThemePreference.light, 'Bright and clean', Icons.light_mode_outlined),
    (AppThemePreference.dark, 'Easy on the eyes at night', Icons.dark_mode_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    final controller = ThemeController.instance;
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return Container(
          decoration: BoxDecoration(
            color: AppColors.current.otherWhite,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.current.greyscale300,
                        borderRadius: BorderRadius.circular(100),
                      ),
                    ),
                  ),
                  const Gap(20),
                  Text('Appearance', style: AppTextStyles.h5Bold),
                  const Gap(4),
                  Text(
                    'Choose how the app looks on your device.',
                    style: AppTextStyles.bodyMedium.copyWith(color: AppColors.current.greyscale600),
                  ),
                  const Gap(16),
                  for (final option in _options) _tile(controller, option.$1, option.$2, option.$3),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _tile(ThemeController controller, AppThemePreference value, String subtitle, IconData icon) {
    final bool selected = controller.preference == value;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => controller.setPreference(value),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? AppColors.current.primary100.withValues(alpha: .6) : AppColors.current.otherWhite,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? AppColors.current.primary500 : AppColors.current.greyscale200,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.current.primary100,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, size: 22, color: AppColors.current.primary500),
            ),
            const Gap(14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(value.label, style: AppTextStyles.bodyLargeBold),
                  const Gap(2),
                  Text(
                    subtitle,
                    style: AppTextStyles.bodyMedium.copyWith(color: AppColors.current.greyscale600),
                  ),
                ],
              ),
            ),
            Icon(
              selected ? Icons.check_circle : Icons.circle_outlined,
              color: selected ? AppColors.current.primary500 : AppColors.current.greyscale400,
            ),
          ],
        ),
      ),
    );
  }
}
