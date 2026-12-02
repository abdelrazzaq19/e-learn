import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_colors.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_text_styles.dart';
import 'package:flutter_bloc_template/base/constants/ui/dimens.dart';
import 'package:flutter_bloc_template/base/shared_view/common_app_bar.dart';
import 'package:flutter_bloc_template/base/shared_view/common_bottom_navigator_bar_background.dart';
import 'package:flutter_bloc_template/base/shared_view/common_button.dart';
import 'package:flutter_bloc_template/base/shared_view/common_scaffold.dart';
import 'package:flutter_bloc_template/data/local/payment_methods_service.dart';
import 'package:flutter_bloc_template/ui/profile/pages/setting_payment/components/add_payment_method_sheet.dart';
import 'package:gap/gap.dart';

@RoutePage()
class SettingPaymentPage extends StatefulWidget {
  const SettingPaymentPage({super.key});

  @override
  State<SettingPaymentPage> createState() => _SettingPaymentPageState();
}

class _SettingPaymentPageState extends State<SettingPaymentPage> {
  @override
  void initState() {
    super.initState();
    PaymentMethodsService.instance.load();
  }

  void _snack(String message, {SnackBarAction? action}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message), action: action));
  }

  Future<void> _add() async {
    final added = await AddPaymentMethodSheet.show(context);
    if (added == true && mounted) _snack('Payment method added.');
  }

  Future<void> _remove(PaymentMethod method) async {
    final index = await PaymentMethodsService.instance.remove(method.id);
    if (!mounted || index < 0) return;
    _snack(
      '${method.title} ${method.detail} removed.',
      action: SnackBarAction(
        label: 'Undo',
        onPressed: () => PaymentMethodsService.instance.restore(method, index),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CommonScaffold(
      appBar: CommonAppBar(
        text: 'Payment',
        titleType: AppBarTitle.widget,
        centerTitle: false,
        onLeadingPressed: () => AutoRouter.of(context).back(),
      ),
      bottomNavigationBar: CommonBottomNavigatorBarBackground(
        visibleBorder: false,
        child: CommonButton(onPressed: _add, title: 'Add new payment method'),
      ),
      body: AnimatedBuilder(
        animation: PaymentMethodsService.instance,
        builder: (context, _) {
          final methods = PaymentMethodsService.instance.methods;
          if (methods.isEmpty) return _empty();
          return ListView.separated(
            padding: const EdgeInsets.all(Dimens.paddingVerticalLarge),
            itemCount: methods.length,
            separatorBuilder: (_, __) => const Gap(14),
            itemBuilder: (_, i) => _item(methods[i]),
          );
        },
      ),
    );
  }

  Widget _item(PaymentMethod m) {
    final isCard = m.kind == PaymentKind.card;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.current.otherWhite,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: m.isDefault
              ? AppColors.current.primary500
              : AppColors.current.greyscale200,
          width: m.isDefault ? 1.5 : 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.current.primary100,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              isCard
                  ? Icons.credit_card_rounded
                  : Icons.account_balance_wallet_rounded,
              color: AppColors.current.primary500,
              size: 26,
            ),
          ),
          const Gap(14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(m.title,
                          style: AppTextStyles.bodyXLargeBold,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                    ),
                    if (m.isDefault) ...[
                      const Gap(8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.current.primary100,
                          borderRadius: BorderRadius.circular(100),
                        ),
                        child: Text(
                          'Default',
                          style: AppTextStyles.bodySmallSemiBold
                              .copyWith(color: AppColors.current.primary500),
                        ),
                      ),
                    ],
                  ],
                ),
                const Gap(2),
                Text(
                  isCard && m.expiry.isNotEmpty
                      ? '${m.detail}  ·  Exp ${m.expiry}'
                      : m.detail,
                  style: AppTextStyles.bodyMedium
                      .copyWith(color: AppColors.current.greyscale600),
                ),
                if (isCard && m.holder.isNotEmpty)
                  Text(
                    m.holder,
                    style: AppTextStyles.bodySmallSemiBold
                        .copyWith(color: AppColors.current.greyscale500),
                  ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            icon: Icon(Icons.more_vert_rounded,
                color: AppColors.current.greyscale600),
            onSelected: (value) {
              if (value == 'default')
                PaymentMethodsService.instance.setDefault(m.id);
              if (value == 'remove') _remove(m);
            },
            itemBuilder: (_) => [
              if (!m.isDefault)
                const PopupMenuItem<String>(
                    value: 'default', child: Text('Set as default')),
              const PopupMenuItem<String>(
                  value: 'remove', child: Text('Remove')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _empty() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                  shape: BoxShape.circle, color: AppColors.current.primary100),
              child: Icon(Icons.credit_card_off_outlined,
                  size: 40, color: AppColors.current.primary500),
            ),
            const Gap(20),
            Text('No payment methods yet',
                style: AppTextStyles.h5Bold, textAlign: TextAlign.center),
            const Gap(8),
            Text(
              'Add a card or an e-wallet to use it when you enroll in a course.',
              style: AppTextStyles.bodyLargeRegular
                  .copyWith(color: AppColors.current.greyscale600),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
