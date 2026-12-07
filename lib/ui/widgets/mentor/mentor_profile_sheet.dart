import 'package:auto_route/auto_route.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_colors.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_text_styles.dart';
import 'package:flutter_bloc_template/base/shared_view/common_button.dart';
import 'package:flutter_bloc_template/base/shared_view/common_image_view.dart';
import 'package:flutter_bloc_template/data/local/course_catalog.dart';
import 'package:flutter_bloc_template/domain/entity/course/course_entity.dart';
import 'package:flutter_bloc_template/domain/entity/course/mentor_entity.dart';
import 'package:flutter_bloc_template/navigation/router.gr.dart';
import 'package:flutter_bloc_template/ui/widgets/person_avatar_widget.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

/// Bottom sheet biodata mentor. Dipakai dari Top Mentors dan halaman About.
class MentorProfileSheet {
  static Future<void> show(BuildContext context, MentorEntity mentor) {
    // Lengkapi data yang kosong (mentor dari API hanya punya nama & jabatan).
    final profile = CourseCatalog.enrich(mentor);
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.88,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (context, controller) =>
            _MentorProfileView(mentor: profile, controller: controller),
      ),
    );
  }
}

class _MentorProfileView extends StatelessWidget {
  const _MentorProfileView({required this.mentor, required this.controller});

  final MentorEntity mentor;
  final ScrollController controller;

  String get _firstName => mentor.name.trim().split(' ').first;

  @override
  Widget build(BuildContext context) {
    final courses =
        CourseCatalog.courses.where((c) => c.mentor.id == mentor.id).toList();

    return Container(
      decoration: BoxDecoration(
        color: AppColors.current.otherWhite,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          const Gap(12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.current.greyscale300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Expanded(
            child: ListView(
              controller: controller,
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
              children: [
                _header(),
                const Gap(24),
                _stats(),
                if (mentor.bio.isNotEmpty) ...[
                  const Gap(28),
                  _title('Tentang Mentor'),
                  const Gap(10),
                  Text(
                    mentor.bio,
                    style: AppTextStyles.bodyLargeRegular.copyWith(
                      color: AppColors.current.greyscale700,
                      height: 1.6,
                    ),
                  ),
                ],
                if (mentor.specialties.isNotEmpty) ...[
                  const Gap(28),
                  _title('Keahlian'),
                  const Gap(12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: mentor.specialties.map(_chip).toList(),
                  ),
                ],
                if (_hasDetails) ...[
                  const Gap(28),
                  _title('Informasi'),
                  const Gap(12),
                  _details(),
                ],
                if (courses.isNotEmpty) ...[
                  const Gap(28),
                  _title('Kursus oleh $_firstName'),
                  const Gap(12),
                  for (final c in courses) ...[
                    _CourseTile(course: c),
                    const Gap(12),
                  ],
                ],
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.fromLTRB(
                24, 12, 24, 16 + MediaQuery.of(context).padding.bottom),
            decoration: BoxDecoration(
              color: AppColors.current.otherWhite,
              border: Border(
                  top: BorderSide(color: AppColors.current.greyscale200)),
            ),
            child: CommonButton(
              fullWidth: true,
              title: 'Kirim Pesan',
              onPressed: () {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(const SnackBar(
                      content: Text('Fitur chat segera hadir.')));
              },
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------- header

  Widget _header() {
    return Column(
      children: [
        PersonAvatarWidget(
          name: mentor.name,
          avatarUrl: mentor.avatarUrl,
          size: 104,
          showRing: true,
        ),
        const Gap(16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                mentor.name,
                style: AppTextStyles.h5Bold,
                textAlign: TextAlign.center,
              ),
            ),
            const Gap(6),
            Icon(Icons.verified_rounded,
                size: 20, color: AppColors.current.primary500),
          ],
        ),
        const Gap(4),
        Text(
          mentor.title,
          style: AppTextStyles.bodyLargeMedium
              .copyWith(color: AppColors.current.greyscale700),
          textAlign: TextAlign.center,
        ),
        if (mentor.location.isNotEmpty) ...[
          const Gap(8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.place_outlined,
                  size: 16, color: AppColors.current.greyscale600),
              const Gap(4),
              Text(
                mentor.location,
                style: AppTextStyles.bodyMedium
                    .copyWith(color: AppColors.current.greyscale600),
              ),
            ],
          ),
        ],
      ],
    );
  }

  // ----------------------------------------------------------------- stats

  Widget _stats() {
    final items = <(String, String)>[
      (mentor.rating.toStringAsFixed(1), 'Rating'),
      if (mentor.students > 0) (_compact(mentor.students), 'Siswa'),
      if (mentor.courses > 0) ('${mentor.courses}', 'Kursus'),
      ('${mentor.experienceYears} th', 'Pengalaman'),
    ];
    final children = <Widget>[];
    for (var i = 0; i < items.length; i++) {
      if (i > 0) {
        children.add(Container(
            width: 1, height: 32, color: AppColors.current.primary200));
      }
      children.add(_stat(items[i].$1, items[i].$2, star: i == 0));
    }
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18),
      decoration: BoxDecoration(
        color: AppColors.current.primary100,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(children: children),
    );
  }

  Widget _stat(String value, String label, {bool star = false}) {
    return Expanded(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (star) ...[
                Icon(Icons.star_rounded,
                    size: 18, color: AppColors.current.warning),
                const Gap(4),
              ],
              Text(value, style: AppTextStyles.h6Bold),
            ],
          ),
          const Gap(4),
          Text(
            label,
            style: AppTextStyles.bodySmallSemiBold
                .copyWith(color: AppColors.current.greyscale700),
          ),
        ],
      ),
    );
  }

  String _compact(int n) =>
      n >= 1000 ? '${(n / 1000).toStringAsFixed(1)}rb' : '$n';

  // --------------------------------------------------------------- details

  bool get _hasDetails =>
      mentor.education.isNotEmpty || mentor.languages.isNotEmpty;

  Widget _details() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.current.otherWhite,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.current.greyscale200),
      ),
      child: Column(
        children: [
          _detailRow(Icons.work_outline_rounded, 'Pengalaman',
              '${mentor.experienceYears} tahun di industri'),
          if (mentor.education.isNotEmpty) ...[
            const Gap(14),
            _detailRow(Icons.school_outlined, 'Pendidikan', mentor.education),
          ],
          if (mentor.languages.isNotEmpty) ...[
            const Gap(14),
            _detailRow(
                Icons.translate_rounded, 'Bahasa', mentor.languages.join(', ')),
          ],
        ],
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.current.primary100,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 20, color: AppColors.current.primary500),
        ),
        const Gap(14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: AppTextStyles.bodySmallMedium
                      .copyWith(color: AppColors.current.greyscale600)),
              const Gap(2),
              Text(value, style: AppTextStyles.bodyMediumSemiBold),
            ],
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------- shared

  Widget _title(String text) => Text(text, style: AppTextStyles.h6Bold);

  Widget _chip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.current.primary100,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Text(
        text,
        style: AppTextStyles.bodyMediumSemiBold.withPrimaryColor(),
      ),
    );
  }
}

class _CourseTile extends StatelessWidget {
  const _CourseTile({required this.course});

  final CourseEntity course;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.current.otherWhite,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: AppColors.current.greyscale200),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          final router = AutoRouter.of(context);
          Navigator.of(context).pop();
          router.push(CourseDetailRoute(id: course.id));
        },
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              CommonImageView(
                  imageUrl: course.image, width: 72, height: 72, radius: 14),
              const Gap(14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      course.title,
                      style: AppTextStyles.bodyLargeBold,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Gap(6),
                    Row(
                      children: [
                        Icon(Icons.star_rounded,
                            size: 16, color: AppColors.current.warning),
                        const Gap(4),
                        Text('${course.rating}',
                            style: AppTextStyles.bodySmallSemiBold),
                        const Gap(10),
                        Text(
                          course.displayPrice(),
                          style:
                              AppTextStyles.bodyMediumBold.withPrimaryColor(),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded,
                  color: AppColors.current.greyscale500),
            ],
          ),
        ),
      ),
    );
  }
}
