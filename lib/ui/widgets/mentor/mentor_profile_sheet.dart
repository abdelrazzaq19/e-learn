import 'package:flutter_bloc_template/base/constants/ui/app_colors.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_text_styles.dart';
import 'package:flutter_bloc_template/base/shared_view/common_button.dart';
import 'package:flutter_bloc_template/base/shared_view/common_image_view.dart';
import 'package:flutter_bloc_template/domain/entity/course/mentor_entity.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

/// Bottom sheet biodata mentor. Dipakai dari Top Mentors dan halaman About.
class MentorProfileSheet {
  static Future<void> show(BuildContext context, MentorEntity mentor) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _MentorProfileView(mentor: mentor),
    );
  }
}

class _MentorProfileView extends StatelessWidget {
  const _MentorProfileView({required this.mentor});

  final MentorEntity mentor;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.current.otherWhite,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(
        24,
        12,
        24,
        24 + MediaQuery.of(context).padding.bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.current.greyscale200,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const Gap(20),
            Center(child: _avatar()),
            const Gap(16),
            Text(mentor.name,
                style: AppTextStyles.h5Bold, textAlign: TextAlign.center),
            const Gap(4),
            Text(mentor.title,
                style: AppTextStyles.bodyMedium
                    .copyWith(color: AppColors.current.greyscale700),
                textAlign: TextAlign.center),
            const Gap(20),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: AppColors.current.primary100,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  _stat('${mentor.rating}', 'Rating'),
                  _stat(_compact(mentor.students), 'Siswa'),
                  _stat('${mentor.courses}', 'Kursus'),
                  _stat('${mentor.experienceYears} th', 'Pengalaman'),
                ],
              ),
            ),
            const Gap(20),
            Text('Keahlian', style: AppTextStyles.h6Bold),
            const Gap(12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: mentor.specialties
                  .map((s) => Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.current.otherWhite,
                          borderRadius: BorderRadius.circular(10),
                          border:
                              Border.all(color: AppColors.current.primary200),
                        ),
                        child: Text(s,
                            style: AppTextStyles.bodyMediumSemiBold
                                .withPrimaryColor()),
                      ))
                  .toList(),
            ),
            if (mentor.bio.isNotEmpty) ...[
              const Gap(20),
              Text('Tentang Mentor', style: AppTextStyles.h6Bold),
              const Gap(12),
              Text(mentor.bio,
                  style: AppTextStyles.bodyMedium
                      .copyWith(color: AppColors.current.greyscale700)),
            ],
            const Gap(24),
            CommonButton(
              title: 'Kirim Pesan',
              onPressed: () {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(const SnackBar(
                      content: Text('Fitur chat segera hadir.')));
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _stat(String value, String label) {
    return Expanded(
      child: Column(
        children: [
          Text(value, style: AppTextStyles.h6Bold),
          const Gap(4),
          Text(label,
              style: AppTextStyles.bodySmallSemiBold
                  .copyWith(color: AppColors.current.greyscale700)),
        ],
      ),
    );
  }

  String _compact(int n) =>
      n >= 1000 ? '${(n / 1000).toStringAsFixed(1)}rb' : '$n';

  Widget _avatar() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [AppColors.current.primary500, AppColors.current.primary200],
        ),
      ),
      child: CircleAvatar(
        radius: 46,
        backgroundColor: AppColors.current.otherWhite,
        child: mentor.avatarUrl.isEmpty
            ? CircleAvatar(
                radius: 44,
                backgroundColor: AppColors.current.primary100,
                child: Text(mentor.initial,
                    style: AppTextStyles.h5Bold.withPrimaryColor()),
              )
            : ClipOval(
                child: CommonImageView(
                    imageUrl: mentor.avatarUrl, width: 88, height: 88),
              ),
      ),
    );
  }
}
