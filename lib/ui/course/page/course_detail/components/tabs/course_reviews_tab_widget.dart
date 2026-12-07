import 'dart:math' as math;

import 'package:flutter_bloc_template/base/constants/ui/app_colors.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_text_styles.dart';
import 'package:flutter_bloc_template/base/constants/ui/dimens.dart';
import 'package:flutter_bloc_template/base/shared_view/common_expandable_text.dart';
import 'package:flutter_bloc_template/domain/entity/course/course_entity.dart';
import 'package:flutter_bloc_template/domain/entity/course/review_entity.dart';
import 'package:flutter_bloc_template/domain/entity/enum/enum.dart';
import 'package:flutter_bloc_template/ui/widgets/person_avatar_widget.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class CourseReviewsTabWidget extends StatefulWidget {
  const CourseReviewsTabWidget(
      {super.key, required this.reviews, required this.course});

  final List<ReviewEntity> reviews;
  final CourseEntity course;

  @override
  State<CourseReviewsTabWidget> createState() => _CourseReviewsTabWidgetState();
}

class _CourseReviewsTabWidgetState extends State<CourseReviewsTabWidget> {
  RatingFilter _filter = RatingFilter.all;

  List<ReviewEntity> get _filtered => _filter == RatingFilter.all
      ? widget.reviews
      : widget.reviews.where((r) => r.rating.round() == _filter.code).toList();

  @override
  Widget build(BuildContext context) {
    final items = _filtered;
    return ListView(
      padding:
          const EdgeInsets.symmetric(horizontal: Dimens.paddingHorizontalLarge)
              .copyWith(top: Dimens.paddingVerticalLarge, bottom: 32),
      children: [
        _summary(),
        const Gap(20),
        _filters(),
        const Gap(20),
        if (widget.reviews.isEmpty)
          _empty('No reviews yet',
              'Be the first to share your experience after taking this course.')
        else if (items.isEmpty)
          _empty('No ${_filter.fromTitle()}-star reviews',
              'Try another rating to see more reviews.')
        else
          for (final r in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: _ReviewCard(key: ValueKey(r.id), item: r),
            ),
      ],
    );
  }

  // --------------------------------------------------------------- summary

  Widget _summary() {
    final rating = widget.course.rating;
    final dist = _distribution(rating); // index 0 = 5 bintang
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.current.otherWhite,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.current.greyscale200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                rating.toStringAsFixed(1),
                style: AppTextStyles.h2Bold.copyWith(height: 1.1),
              ),
              const Gap(6),
              _Stars(rating: rating, size: 18),
              const Gap(8),
              Text(
                '${NumberFormat.decimalPattern().format(widget.course.reviewsCount)} reviews',
                style: AppTextStyles.bodySmallMedium
                    .copyWith(color: AppColors.current.greyscale600),
              ),
            ],
          ),
          const Gap(24),
          Expanded(
            child: Column(
              children: [
                for (var i = 0; i < 5; i++) ...[
                  if (i > 0) const Gap(6),
                  _bar(5 - i, dist[i]),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _bar(int star, double percent) {
    return Row(
      children: [
        SizedBox(
          width: 10,
          child: Text('$star',
              style: AppTextStyles.bodySmallSemiBold
                  .copyWith(color: AppColors.current.greyscale700)),
        ),
        const Gap(6),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(100),
            child: LinearProgressIndicator(
              value: percent,
              minHeight: 6,
              backgroundColor: AppColors.current.greyscale200,
              color: AppColors.current.warning,
            ),
          ),
        ),
        const Gap(8),
        SizedBox(
          width: 34,
          child: Text(
            '${(percent * 100).round()}%',
            textAlign: TextAlign.right,
            style: AppTextStyles.bodyXSmallMedium
                .copyWith(color: AppColors.current.greyscale600),
          ),
        ),
      ],
    );
  }

  /// Perkiraan sebaran bintang (5 → 1) dari rata-rata rating, karena API
  /// belum menyediakan rinciannya. Ganti dengan data asli jika sudah ada.
  List<double> _distribution(double mean) {
    final target = mean.clamp(1.2, 4.95).toDouble();
    double lo = -3, hi = 6;
    List<double> weights(double a) =>
        [for (var k = 1; k <= 5; k++) math.exp(a * k)];
    double meanOf(double a) {
      final w = weights(a);
      final sum = w.fold<double>(0, (p, e) => p + e);
      var m = 0.0;
      for (var k = 1; k <= 5; k++) {
        m += k * w[k - 1];
      }
      return m / sum;
    }

    for (var i = 0; i < 40; i++) {
      final mid = (lo + hi) / 2;
      if (meanOf(mid) < target) {
        lo = mid;
      } else {
        hi = mid;
      }
    }
    final w = weights((lo + hi) / 2);
    final sum = w.fold<double>(0, (p, e) => p + e);
    return [for (var k = 5; k >= 1; k--) w[k - 1] / sum];
  }

  // --------------------------------------------------------------- filters

  Widget _filters() {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: RatingFilter.values.length,
        separatorBuilder: (_, __) => const Gap(10),
        itemBuilder: (_, int index) {
          final item = RatingFilter.values[index];
          final selected = item == _filter;
          final fg = selected
              ? AppColors.current.onPrimary
              : AppColors.current.greyscale700;
          return GestureDetector(
            onTap: () => setState(() => _filter = item),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected
                    ? AppColors.current.primary500
                    : AppColors.current.otherWhite,
                borderRadius: BorderRadius.circular(100),
                border: Border.all(
                  color: selected
                      ? AppColors.current.primary500
                      : AppColors.current.greyscale300,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (item != RatingFilter.all) ...[
                    Icon(Icons.star_rounded,
                        size: 16,
                        color: selected
                            ? AppColors.current.onPrimary
                            : AppColors.current.warning),
                    const Gap(6),
                  ],
                  Text(item.fromTitle(),
                      style:
                          AppTextStyles.bodyMediumSemiBold.copyWith(color: fg)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _empty(String title, String message) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 16),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
                shape: BoxShape.circle, color: AppColors.current.primary100),
            child: Icon(Icons.rate_review_outlined,
                size: 32, color: AppColors.current.primary500),
          ),
          const Gap(16),
          Text(title, style: AppTextStyles.h6Bold),
          const Gap(6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMedium
                .copyWith(color: AppColors.current.greyscale600),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------ item

class _ReviewCard extends StatefulWidget {
  const _ReviewCard({super.key, required this.item});

  final ReviewEntity item;

  @override
  State<_ReviewCard> createState() => _ReviewCardState();
}

class _ReviewCardState extends State<_ReviewCard> {
  bool _liked = false;

  int get _baseLikes =>
      widget.item.id.codeUnits.fold<int>(0, (p, e) => p + e) % 38 + 3;

  String get _name => widget.item.reviewerName.trim().isEmpty
      ? 'Learner'
      : widget.item.reviewerName;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final date = _timeAgo(item.createdAt);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.current.otherWhite,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.current.greyscale200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              PersonAvatarWidget(
                  name: _name, avatarUrl: item.reviewerAvatar, size: 44),
              const Gap(12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_name,
                        style: AppTextStyles.bodyLargeBold,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                    const Gap(4),
                    Row(
                      children: [
                        _Stars(rating: item.rating, size: 14),
                        if (date.isNotEmpty) ...[
                          const Gap(8),
                          Flexible(
                            child: Text(
                              date,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.bodySmallMedium.copyWith(
                                  color: AppColors.current.greyscale600),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (item.comment.trim().isNotEmpty) ...[
            const Gap(14),
            CommonExpandableText(content: item.comment, limitCharacters: 180),
          ],
          const Gap(4),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _liked = !_liked),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _liked
                        ? Icons.thumb_up_alt_rounded
                        : Icons.thumb_up_alt_outlined,
                    size: 18,
                    color: _liked
                        ? AppColors.current.primary500
                        : AppColors.current.greyscale600,
                  ),
                  const Gap(8),
                  Text(
                    'Helpful (${_baseLikes + (_liked ? 1 : 0)})',
                    style: AppTextStyles.bodySmallSemiBold.copyWith(
                      color: _liked
                          ? AppColors.current.primary500
                          : AppColors.current.greyscale700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _timeAgo(String iso) {
    final d = DateTime.tryParse(iso);
    if (d == null) return '';
    final diff = DateTime.now().difference(d);
    if (diff.isNegative || diff.inDays < 1) return 'Today';
    final days = diff.inDays;
    if (days < 7) return days == 1 ? 'Yesterday' : '$days days ago';
    if (days < 30) {
      final w = days ~/ 7;
      return w == 1 ? '1 week ago' : '$w weeks ago';
    }
    if (days < 365) {
      final m = days ~/ 30;
      return m == 1 ? '1 month ago' : '$m months ago';
    }
    final y = days ~/ 365;
    return y == 1 ? '1 year ago' : '$y years ago';
  }
}

class _Stars extends StatelessWidget {
  const _Stars({required this.rating, required this.size});

  final double rating;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final IconData icon;
        if (rating >= i + 0.75) {
          icon = Icons.star_rounded;
        } else if (rating >= i + 0.25) {
          icon = Icons.star_half_rounded;
        } else {
          icon = Icons.star_outline_rounded;
        }
        return Icon(icon, size: size, color: AppColors.current.warning);
      }),
    );
  }
}
