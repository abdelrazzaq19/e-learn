import 'package:material_ui/material_ui.dart';
import 'package:gap/gap.dart';

import 'package:flutter_bloc_template/base/constants/ui/app_text_styles.dart';
import 'package:flutter_bloc_template/base/constants/ui/dimens.dart';
import 'package:flutter_bloc_template/resource/generated/assets.gen.dart';

class OnboardingPageViewWidget extends StatelessWidget {
  const OnboardingPageViewWidget({super.key, required this.path, required this.title});

  final String path;
  final String title;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: Dimens.paddingHorizontalLarge),
      physics: const ClampingScrollPhysics(),
      child: Column(
        children: [
          const Gap(kToolbarHeight),
          AspectRatio(
            aspectRatio: .97,
            child: AssetGenImage(path).image(),
          ),
          const Gap(16),
          Center(child: Text(title, style: AppTextStyles.h3Bold, textAlign: TextAlign.center)),
        ],
      ),
    );
  }
}
