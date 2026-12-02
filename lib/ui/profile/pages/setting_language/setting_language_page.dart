import 'package:auto_route/annotations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_colors.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_text_styles.dart';
import 'package:flutter_bloc_template/base/constants/ui/dimens.dart';
import 'package:flutter_bloc_template/base/locale/locale_controller.dart';
import 'package:flutter_bloc_template/base/shared_view/common_app_bar.dart';
import 'package:flutter_bloc_template/base/shared_view/common_scaffold.dart';
import 'package:gap/gap.dart';

@RoutePage()
class SettingLanguagePage extends StatefulWidget {
  const SettingLanguagePage({super.key});

  @override
  State<SettingLanguagePage> createState() => _SettingLanguagePageState();
}

class _SettingLanguagePageState extends State<SettingLanguagePage> {
  @override
  Widget build(BuildContext context) {
    return CommonScaffold(
      appBar: CommonAppBar(text: 'Language', centerTitle: false),
      body: AnimatedBuilder(
        animation: LocaleController.instance,
        builder: (context, _) {
          final selected = LocaleController.instance.language;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(Dimens.paddingVerticalLarge),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.current.otherWhite,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppColors.current.greyscale200),
                  ),
                  child: Column(
                    children: [
                      for (var i = 0; i < AppLanguage.values.length; i++) ...[
                        _item(AppLanguage.values[i], selected),
                        if (i != AppLanguage.values.length - 1)
                          Divider(
                              height: 1,
                              indent: 16,
                              endIndent: 16,
                              color: AppColors.current.greyscale200),
                      ],
                    ],
                  ),
                ),
                const Gap(12),
                Text(
                  'Menus, login, and onboarding follow the language you choose. Other screens are still in English for now.',
                  style: AppTextStyles.bodyMedium
                      .copyWith(color: AppColors.current.greyscale600),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _item(AppLanguage language, AppLanguage selected) {
    final isSelected = language == selected;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => LocaleController.instance.setLanguage(language),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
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
              child: Text(
                language.code.toUpperCase(),
                style: AppTextStyles.bodyLargeBold
                    .copyWith(color: AppColors.current.primary500),
              ),
            ),
            const Gap(16),
            Expanded(
                child:
                    Text(language.label, style: AppTextStyles.bodyLargeBold)),
            Icon(
              isSelected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: isSelected
                  ? AppColors.current.primary500
                  : AppColors.current.greyscale500,
            ),
          ],
        ),
      ),
    );
  }
}
