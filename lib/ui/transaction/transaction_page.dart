import 'package:auto_route/auto_route.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_colors.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_text_styles.dart';
import 'package:flutter_bloc_template/base/extension/num_extension.dart';
import 'package:flutter_bloc_template/base/shared_view/common_button.dart';
import 'package:flutter_bloc_template/base/shared_view/common_image_view.dart';
import 'package:flutter_bloc_template/data/local/course_catalog.dart';
import 'package:flutter_bloc_template/data/local/enrollment_service.dart';
import 'package:flutter_bloc_template/ui/transaction/components/receipt_sheet.dart';
import 'package:flutter_bloc_template/ui/widgets/course/course_category_name_widget.dart';
import 'package:flutter_bloc_template/ui/widgets/custom_chip_widget.dart';
import 'package:gap/gap.dart';

import '../../base/shared_view/common_app_bar.dart';
import '../../base/shared_view/common_scaffold.dart';

enum _TxFilter { all, thisMonth, earlier }

@RoutePage()
class TransactionPage extends StatefulWidget {
  const TransactionPage({super.key});

  @override
  State<TransactionPage> createState() => _TransactionPageState();
}

class _TransactionPageState extends State<TransactionPage> {
  _TxFilter _filter = _TxFilter.all;

  static String _filterLabel(_TxFilter f) => switch (f) {
        _TxFilter.all => 'All',
        _TxFilter.thisMonth => 'This month',
        _TxFilter.earlier => 'Earlier',
      };

  /// Harga yang tercatat saat enroll. Untuk data lama (0), coba cari di katalog.
  int? _priceOf(EnrolledCourse c) {
    if (c.price > 0) return c.price;
    return CourseCatalog.courseById(c.id)?.price;
  }

  bool _isThisMonth(DateTime d) {
    final now = DateTime.now();
    return d.year == now.year && d.month == now.month;
  }

  @override
  Widget build(BuildContext context) {
    return CommonScaffold(
      appBar: CommonAppBar(
        text: 'Transaction',
        automaticallyImplyLeading: false,
        leadingWidth: 0,
        leadingIcon: LeadingIcon.none,
        centerTitle: false,
      ),
      body: AnimatedBuilder(
        animation: EnrollmentService.instance,
        builder: (context, _) {
          final all = List<EnrolledCourse>.from(EnrollmentService.instance.all)
            ..sort((a, b) => b.enrolledAt.compareTo(a.enrolledAt));

          if (all.isEmpty) return _empty(context);

          final filtered = all.where((c) {
            return switch (_filter) {
              _TxFilter.all => true,
              _TxFilter.thisMonth => _isThisMonth(c.enrolledAt),
              _TxFilter.earlier => !_isThisMonth(c.enrolledAt),
            };
          }).toList();

          return ListView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
            children: [
              _summary(all),
              const Gap(20),
              _filters(),
              const Gap(16),
              if (filtered.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: Text(
                    'No transactions in this period.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodyLargeRegular
                        .copyWith(color: AppColors.current.greyscale600),
                  ),
                )
              else
                ..._grouped(context, filtered),
            ],
          );
        },
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Ringkasan & filter
  // ---------------------------------------------------------------------------

  Widget _summary(List<EnrolledCourse> all) {
    final known = all.map(_priceOf).whereType<int>();
    final total = known.fold<int>(0, (sum, p) => sum + p);
    final onPrimary = AppColors.current.onPrimary;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.current.primary500,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.current.primary500.withValues(alpha: .28),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Total spent',
                  style: AppTextStyles.bodyMedium
                      .copyWith(color: onPrimary.withValues(alpha: .85)),
                ),
                const Gap(6),
                Text(
                  total.toDouble().convertToUSD(),
                  style: AppTextStyles.h4Bold.copyWith(color: onPrimary),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: onPrimary.withValues(alpha: .18),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Text('${all.length}',
                    style: AppTextStyles.h5Bold.copyWith(color: onPrimary)),
                Text(
                  all.length == 1 ? 'course' : 'courses',
                  style: AppTextStyles.bodySmallSemiBold
                      .copyWith(color: onPrimary.withValues(alpha: .85)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _filters() {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _TxFilter.values.length,
        separatorBuilder: (_, __) => const Gap(10),
        itemBuilder: (_, i) {
          final f = _TxFilter.values[i];
          return CustomChipWidget(
            label: _filterLabel(f),
            selected: _filter == f,
            onSelected: (_) => setState(() => _filter = f),
          );
        },
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Daftar transaksi
  // ---------------------------------------------------------------------------

  List<Widget> _grouped(BuildContext context, List<EnrolledCourse> items) {
    final widgets = <Widget>[];
    String? lastMonth;
    for (final c in items) {
      final month = DateFormat('MMMM yyyy').format(c.enrolledAt);
      if (month != lastMonth) {
        lastMonth = month;
        widgets
          ..add(Padding(
            padding: EdgeInsets.only(top: widgets.isEmpty ? 0 : 8, bottom: 12),
            child: Text(month, style: AppTextStyles.bodyXLargeBold),
          ));
      }
      widgets
        ..add(_item(context, c))
        ..add(const Gap(14));
    }
    return widgets;
  }

  Widget _item(BuildContext context, EnrolledCourse c) {
    final price = _priceOf(c);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => ReceiptSheet.show(context, c, price: price),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.current.otherWhite,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.current.greyscale200),
        ),
        child: Column(
          children: [
            Row(
              children: [
                CommonImageView(
                    imageUrl: c.image, width: 76, height: 76, radius: 16),
                const Gap(14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CourseCategoryNameWidget(name: c.category),
                      const Gap(6),
                      Text(
                        c.title,
                        style: AppTextStyles.bodyLargeBold,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const Gap(4),
                      Text(
                        DateFormat('d MMM yyyy, HH:mm').format(c.enrolledAt),
                        style: AppTextStyles.bodyMedium
                            .copyWith(color: AppColors.current.greyscale600),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Gap(12),
            Divider(height: 1, color: AppColors.current.greyscale200),
            const Gap(12),
            Row(
              children: [
                Text(
                  price == null ? '-' : price.toDouble().convertToUSD(),
                  style: AppTextStyles.bodyXLargeBold
                      .copyWith(color: AppColors.current.primary500),
                ),
                const Gap(10),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.current.primary100,
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Text(
                    'Success',
                    style: AppTextStyles.bodySmallSemiBold
                        .copyWith(color: AppColors.current.primary500),
                  ),
                ),
                const Spacer(),
                Text(
                  'E-Receipt',
                  style: AppTextStyles.bodyMediumBold
                      .copyWith(color: AppColors.current.primary500),
                ),
                const Gap(4),
                Icon(Icons.chevron_right_rounded,
                    size: 20, color: AppColors.current.primary500),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Kosong
  // ---------------------------------------------------------------------------

  Widget _empty(BuildContext context) {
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
              child: Icon(Icons.receipt_long_outlined,
                  size: 40, color: AppColors.current.primary500),
            ),
            const Gap(20),
            Text('No transactions yet',
                style: AppTextStyles.h5Bold, textAlign: TextAlign.center),
            const Gap(8),
            Text(
              'When you enroll in a course, your receipt will show up here.',
              style: AppTextStyles.bodyLargeRegular
                  .copyWith(color: AppColors.current.greyscale600),
              textAlign: TextAlign.center,
            ),
            const Gap(24),
            CommonButton(
              onPressed: () => AutoTabsRouter.of(context).setActiveIndex(0),
              title: 'Browse courses',
              size: CommonButtonSize.small,
            ),
          ],
        ),
      ),
    );
  }
}
