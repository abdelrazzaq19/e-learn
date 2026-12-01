import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_colors.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_text_styles.dart';
import 'package:flutter_bloc_template/base/extension/num_extension.dart';
import 'package:flutter_bloc_template/base/shared_view/common_button.dart';
import 'package:flutter_bloc_template/data/local/enrollment_service.dart';
import 'package:gap/gap.dart';

/// Kode pesanan yang dibuat dari waktu pengambilan kursus.
String orderIdOf(EnrolledCourse course) =>
    'TRX-${course.enrolledAt.millisecondsSinceEpoch.toRadixString(36).toUpperCase()}';

/// E-receipt untuk satu transaksi. [price] null berarti harga tidak tercatat.
abstract final class ReceiptSheet {
  static Future<void> show(BuildContext context, EnrolledCourse course,
      {required int? price}) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ReceiptContent(course: course, price: price),
    );
  }
}

class _ReceiptContent extends StatelessWidget {
  const _ReceiptContent({required this.course, required this.price});

  final EnrolledCourse course;
  final int? price;

  @override
  Widget build(BuildContext context) {
    final orderId = orderIdOf(course);
    final amount = price == null ? '-' : price!.toDouble().convertToUSD();
    return Container(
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
              Center(
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.current.primary100),
                  child: Icon(Icons.receipt_long_rounded,
                      size: 32, color: AppColors.current.primary500),
                ),
              ),
              const Gap(14),
              Center(child: Text('E-Receipt', style: AppTextStyles.h5Bold)),
              const Gap(4),
              Center(
                child: Text(
                  amount,
                  style: AppTextStyles.h4Bold
                      .copyWith(color: AppColors.current.primary500),
                ),
              ),
              const Gap(20),
              Divider(color: AppColors.current.greyscale200),
              _row('Course', course.title),
              _row('Category', course.category),
              _row('Order ID', orderId),
              _row('Date',
                  DateFormat('d MMM yyyy, HH:mm').format(course.enrolledAt)),
              _row('Price', amount),
              _row('Status', 'Success'),
              Divider(color: AppColors.current.greyscale200),
              const Gap(16),
              CommonButton(
                onPressed: () async {
                  final messenger = ScaffoldMessenger.of(context);
                  await Clipboard.setData(ClipboardData(text: orderId));
                  messenger
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                        const SnackBar(content: Text('Order ID copied.')));
                },
                title: 'Copy order ID',
                fullWidth: true,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 96,
            child: Text(label,
                style: AppTextStyles.bodyLargeRegular
                    .copyWith(color: AppColors.current.greyscale600)),
          ),
          Expanded(
            child: Text(value,
                style: AppTextStyles.bodyLargeBold, textAlign: TextAlign.right),
          ),
        ],
      ),
    );
  }
}
