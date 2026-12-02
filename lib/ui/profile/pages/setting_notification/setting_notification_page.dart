import 'package:auto_route/annotations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_colors.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_text_styles.dart';
import 'package:flutter_bloc_template/base/constants/ui/dimens.dart';
import 'package:flutter_bloc_template/base/helper/duration_provider.dart';
import 'package:flutter_bloc_template/base/shared_view/common_app_bar.dart';
import 'package:flutter_bloc_template/base/shared_view/common_scaffold.dart';
import 'package:flutter_bloc_template/data/local/notification_settings_service.dart';
import 'package:flutter_bloc_template/domain/entity/enum/enum.dart';
import 'package:flutter_bloc_template/resource/generated/assets.gen.dart';
import 'package:gap/gap.dart';

@RoutePage()
class SettingNotificationPage extends StatefulWidget {
  const SettingNotificationPage({super.key});

  @override
  State<SettingNotificationPage> createState() =>
      _SettingNotificationPageState();
}

class _SettingNotificationPageState extends State<SettingNotificationPage> {
  static const _general = [
    NotificationSetting.general,
    NotificationSetting.sound,
    NotificationSetting.vibrate,
  ];

  static const _updates = [
    NotificationSetting.specialOffers,
    NotificationSetting.promoDiscount,
    NotificationSetting.payments,
    NotificationSetting.cashback,
    NotificationSetting.appUpdates,
    NotificationSetting.newServiceAvailable,
    NotificationSetting.newTipsAvailable,
  ];

  static String _description(NotificationSetting e) => switch (e) {
        NotificationSetting.general => 'Turn all notifications on or off.',
        NotificationSetting.sound => 'Play a sound for new notifications.',
        NotificationSetting.vibrate => 'Vibrate for new notifications.',
        NotificationSetting.specialOffers => 'Special offers picked for you.',
        NotificationSetting.promoDiscount => 'Promos and course discounts.',
        NotificationSetting.payments => 'Receipts and payment updates.',
        NotificationSetting.cashback => 'Cashback and rewards.',
        NotificationSetting.appUpdates => 'News about new app versions.',
        NotificationSetting.newServiceAvailable => 'New features and services.',
        NotificationSetting.newTipsAvailable => 'Learning tips and reminders.',
      };

  @override
  void initState() {
    super.initState();
    NotificationSettingsService.instance.load();
  }

  @override
  Widget build(BuildContext context) {
    return CommonScaffold(
      appBar: CommonAppBar(text: 'Notification', centerTitle: false),
      body: AnimatedBuilder(
        animation: NotificationSettingsService.instance,
        builder: (context, _) {
          final service = NotificationSettingsService.instance;
          final masterOn = service.isEnabled(NotificationSetting.general);
          return SingleChildScrollView(
            padding: const EdgeInsets.all(Dimens.paddingVerticalLarge),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _section('Notifications', _general, service, masterOn),
                const Gap(24),
                _section('Updates and offers', _updates, service, masterOn),
                const Gap(8),
                Text(
                  'Your choices are saved on this device. Push notifications will be delivered once they are enabled for the app.',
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

  Widget _section(String title, List<NotificationSetting> items,
      NotificationSettingsService service, bool masterOn) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 10),
          child: Text(
            title,
            style: AppTextStyles.bodyMediumBold
                .copyWith(color: AppColors.current.greyscale600),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppColors.current.otherWhite,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.current.greyscale200),
          ),
          child: Column(
            children: [
              for (var i = 0; i < items.length; i++) ...[
                _item(items[i], service, masterOn),
                if (i != items.length - 1)
                  Divider(
                      height: 1,
                      indent: 16,
                      endIndent: 16,
                      color: AppColors.current.greyscale200),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _item(NotificationSetting e, NotificationSettingsService service,
      bool masterOn) {
    final isMaster = e == NotificationSetting.general;
    final enabled = service.isEnabled(e);
    // Kalau notifikasi umum dimatikan, pilihan lain ikut redup dan tidak bisa diubah.
    final locked = !isMaster && !masterOn;

    return Opacity(
      opacity: locked ? 0.45 : 1,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: locked ? null : () => service.toggle(e),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(e.fromTitle(), style: AppTextStyles.bodyLargeBold),
                    const Gap(2),
                    Text(
                      _description(e),
                      style: AppTextStyles.bodyMedium
                          .copyWith(color: AppColors.current.greyscale600),
                    ),
                  ],
                ),
              ),
              const Gap(12),
              AnimatedSwitcher(
                duration: const ShortDuration(),
                transitionBuilder: (child, animation) =>
                    FadeTransition(opacity: animation, child: child),
                child: SizedBox(
                  key: ValueKey('setting-${e.name}-$enabled'),
                  child: enabled
                      ? Assets.icons.toggleEnable.svg()
                      : Assets.icons.toggleDisabled.svg(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
