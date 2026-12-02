import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_colors.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_text_styles.dart';
import 'package:flutter_bloc_template/base/shared_view/common_button.dart';
import 'package:flutter_bloc_template/base/shared_view/common_text_field.dart';
import 'package:flutter_bloc_template/data/local/payment_methods_service.dart';
import 'package:flutter_bloc_template/ui/widgets/custom_chip_widget.dart';
import 'package:gap/gap.dart';

/// Form untuk menambah kartu atau e-wallet.
/// Nomor kartu lengkap tidak disimpan, hanya merek dan 4 digit terakhir.
abstract final class AddPaymentMethodSheet {
  static Future<bool?> show(BuildContext context) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _AddPaymentContent(),
    );
  }
}

class _AddPaymentContent extends StatefulWidget {
  const _AddPaymentContent();

  @override
  State<_AddPaymentContent> createState() => _AddPaymentContentState();
}

class _AddPaymentContentState extends State<_AddPaymentContent> {
  static const _wallets = ['GoPay', 'OVO', 'DANA', 'ShopeePay'];

  PaymentKind _kind = PaymentKind.card;
  String _wallet = _wallets.first;

  final TextEditingController _holder = TextEditingController();
  final TextEditingController _number = TextEditingController();
  final TextEditingController _expiry = TextEditingController();
  final TextEditingController _phone = TextEditingController();

  String? _holderError;
  String? _numberError;
  String? _expiryError;
  String? _phoneError;
  bool _saving = false;

  @override
  void dispose() {
    _holder.dispose();
    _number.dispose();
    _expiry.dispose();
    _phone.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Validasi
  // ---------------------------------------------------------------------------

  String _digits(String v) => v.replaceAll(RegExp(r'\D'), '');

  /// Algoritma Luhn untuk memeriksa nomor kartu.
  bool _luhn(String number) {
    var sum = 0;
    var alternate = false;
    for (var i = number.length - 1; i >= 0; i--) {
      var n = int.parse(number[i]);
      if (alternate) {
        n *= 2;
        if (n > 9) n -= 9;
      }
      sum += n;
      alternate = !alternate;
    }
    return sum % 10 == 0;
  }

  String _brand(String n) {
    if (n.startsWith('4')) return 'Visa';
    if (RegExp(r'^(5[1-5]|2(2[2-9]|[3-6]\d|7[01]|720))').hasMatch(n))
      return 'Mastercard';
    if (RegExp(r'^3[47]').hasMatch(n)) return 'American Express';
    if (n.startsWith('35')) return 'JCB';
    return 'Card';
  }

  String? _checkExpiry(String value) {
    final m = RegExp(r'^(\d{2})\s*/\s*(\d{2})$').firstMatch(value.trim());
    if (m == null) return 'Use the format MM/YY.';
    final month = int.parse(m.group(1)!);
    final year = 2000 + int.parse(m.group(2)!);
    if (month < 1 || month > 12) return 'Enter a valid month.';
    final now = DateTime.now();
    final endOfMonth = DateTime(year, month + 1, 0, 23, 59);
    if (endOfMonth.isBefore(now)) return 'This card has expired.';
    return null;
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    PaymentMethod method;

    if (_kind == PaymentKind.card) {
      final number = _digits(_number.text);
      final holderError =
          _holder.text.trim().length < 2 ? 'Enter the name on the card.' : null;
      final numberError =
          (number.length < 13 || number.length > 19 || !_luhn(number))
              ? 'Enter a valid card number.'
              : null;
      final expiryError = _checkExpiry(_expiry.text);
      setState(() {
        _holderError = holderError;
        _numberError = numberError;
        _expiryError = expiryError;
      });
      if (holderError != null || numberError != null || expiryError != null)
        return;
      method = PaymentMethod(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        kind: PaymentKind.card,
        title: _brand(number),
        detail: '•••• ${number.substring(number.length - 4)}',
        holder: _holder.text.trim(),
        expiry: _expiry.text.trim(),
      );
    } else {
      final phone = _digits(_phone.text);
      final phoneError = (phone.length < 9 || phone.length > 14)
          ? 'Enter a valid phone number.'
          : null;
      setState(() => _phoneError = phoneError);
      if (phoneError != null) return;
      method = PaymentMethod(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        kind: PaymentKind.ewallet,
        title: _wallet,
        detail: '•••• ${phone.substring(phone.length - 4)}',
      );
    }

    setState(() => _saving = true);
    await PaymentMethodsService.instance.add(method);
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  // ---------------------------------------------------------------------------
  // Tampilan
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.92),
        decoration: BoxDecoration(
          color: AppColors.current.otherWhite,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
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
                Text('Add payment method', style: AppTextStyles.h5Bold),
                const Gap(16),
                Row(
                  children: [
                    CustomChipWidget(
                      label: 'Card',
                      selected: _kind == PaymentKind.card,
                      onSelected: (_) =>
                          setState(() => _kind = PaymentKind.card),
                    ),
                    const Gap(10),
                    CustomChipWidget(
                      label: 'E-wallet',
                      selected: _kind == PaymentKind.ewallet,
                      onSelected: (_) =>
                          setState(() => _kind = PaymentKind.ewallet),
                    ),
                  ],
                ),
                const Gap(18),
                if (_kind == PaymentKind.card)
                  ..._cardForm()
                else
                  ..._walletForm(),
                const Gap(24),
                CommonButton(
                  onPressed: _save,
                  title: 'Add',
                  fullWidth: true,
                  loading: _saving,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _cardForm() {
    return [
      CommonTextField(
        controller: _holder,
        hintText: 'Name on card',
        errorText: _holderError,
        onChanged: (_) {
          if (_holderError != null) setState(() => _holderError = null);
        },
      ),
      const Gap(12),
      CommonTextField(
        controller: _number,
        hintText: 'Card number',
        keyboardType: TextInputType.number,
        errorText: _numberError,
        onChanged: (_) {
          if (_numberError != null) setState(() => _numberError = null);
        },
      ),
      const Gap(12),
      CommonTextField(
        controller: _expiry,
        hintText: 'Expiry (MM/YY)',
        keyboardType: TextInputType.datetime,
        errorText: _expiryError,
        onChanged: (_) {
          if (_expiryError != null) setState(() => _expiryError = null);
        },
      ),
      const Gap(12),
      Text(
        'For your safety we only keep the card brand and the last 4 digits. The full number and security code are never saved.',
        style: AppTextStyles.bodyMedium
            .copyWith(color: AppColors.current.greyscale600),
      ),
    ];
  }

  List<Widget> _walletForm() {
    return [
      Wrap(
        spacing: 10,
        runSpacing: 10,
        children: _wallets
            .map((w) => CustomChipWidget(
                  label: w,
                  selected: _wallet == w,
                  onSelected: (_) => setState(() => _wallet = w),
                ))
            .toList(),
      ),
      const Gap(16),
      CommonTextField(
        controller: _phone,
        hintText: 'Phone number linked to $_wallet',
        keyboardType: TextInputType.phone,
        errorText: _phoneError,
        onChanged: (_) {
          if (_phoneError != null) setState(() => _phoneError = null);
        },
      ),
      const Gap(12),
      Text(
        'Only the last 4 digits of the number are kept on this device.',
        style: AppTextStyles.bodyMedium
            .copyWith(color: AppColors.current.greyscale600),
      ),
    ];
  }
}
