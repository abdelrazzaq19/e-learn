import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_text_styles.dart';
import 'package:flutter_bloc_template/base/constants/ui/dimens.dart';
import 'package:flutter_bloc_template/data/local/local_auth_service.dart';
import 'package:flutter_bloc_template/data/remote/firebase_auth_service.dart';
import 'package:flutter_bloc_template/domain/entity/enum/enum.dart';
import 'package:flutter_bloc_template/navigation/router.gr.dart';
import 'package:collection/collection.dart';
import 'package:gap/gap.dart';

import 'package:flutter_bloc_template/base/constants/ui/app_colors.dart';
import 'package:flutter_bloc_template/resource/generated/l10n.dart';

class SocialAuthProviderPage extends StatelessWidget {
  const SocialAuthProviderPage({
    super.key,
    this.hideLabel = false,
  });

  final bool hideLabel;

  @override
  Widget build(BuildContext context) {
    if (hideLabel) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.center,
        children: _items(context),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: _items(context),
    );
  }

  List<Widget> _items(BuildContext context) {
    return SocialAuthProvider.values.mapIndexed<Widget>(
      (idx, e) {
        bool isLast = idx == SocialAuthProvider.values.length - 1;
        final tile = _tappable(
            context,
            e,
            Container(
              alignment: Alignment.center,
              width: hideLabel ? null : double.infinity,
              padding: EdgeInsets.symmetric(
                  vertical: 16,
                  horizontal: hideLabel ? 0 : Dimens.paddingHorizontal),
              decoration: BoxDecoration(
                color: AppColors.current.otherWhite,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.current.greyscale200),
                boxShadow: [
                  BoxShadow(
                      offset: const Offset(0, 4),
                      blurRadius: 12,
                      color: const Color(0xff0F172A).withValues(alpha: .03))
                ],
              ),
              child: _child(e),
            ));
        if (hideLabel) {
          return Expanded(
            child: Padding(
                padding:
                    isLast ? EdgeInsets.zero : const EdgeInsets.only(right: 12),
                child: tile),
          );
        }
        return Padding(
            padding:
                isLast ? EdgeInsets.zero : const EdgeInsets.only(bottom: 12),
            child: tile);
      },
    ).toList();
  }

  Widget _tappable(BuildContext context, SocialAuthProvider e, Widget child) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _onTap(context, e),
      child: child,
    );
  }

  Future<void> _onTap(BuildContext context, SocialAuthProvider e) async {
    final messenger = ScaffoldMessenger.of(context);
    final router = AutoRouter.of(context);

    if (e != SocialAuthProvider.google) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
            content: Text(
                '${e.fromTitle()} sign-in isn\'t available yet. Please use your email.')));
      return;
    }

    try {
      await FirebaseAuthService.instance.signInWithGoogle();
      router.replaceAll([const MainRoute()]);
    } on AuthFailure catch (err) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(err.message)));
    }
  }

  Widget _child(SocialAuthProvider e) {
    if (hideLabel) return e.fromWidget();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        e.fromWidget(),
        const Gap(12),
        Text(S.current.continue_with(e.fromTitle()),
            style: AppTextStyles.bodyLargeSemiBold),
      ],
    );
  }
}
