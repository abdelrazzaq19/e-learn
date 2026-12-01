import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_colors.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_text_styles.dart';
import 'package:flutter_bloc_template/data/local/enrollment_service.dart';

/// Ringkasan belajar di profil: jumlah kursus, kursus selesai, dan streak harian.
/// Diketuk untuk membuka tab My Course.
class ProfileStatsWidget extends StatelessWidget {
  const ProfileStatsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: EnrollmentService.instance,
      builder: (context, _) {
        final service = EnrollmentService.instance;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => AutoTabsRouter.of(context).setActiveIndex(1),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 18),
            decoration: BoxDecoration(
              color: AppColors.current.otherWhite,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.current.greyscale200),
            ),
            child: Row(
              children: [
                _stat('${service.all.length}', 'Courses'),
                _divider(),
                _stat('${service.completedCourseCount}', 'Completed'),
                _divider(),
                _stat('${service.currentStreak}', 'Day streak'),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _stat(String value, String label) {
    return Expanded(
      child: Column(
        children: [
          Text(value,
              style: AppTextStyles.h4Bold
                  .copyWith(color: AppColors.current.primary500)),
          const SizedBox(height: 2),
          Text(label,
              style: AppTextStyles.bodyMedium
                  .copyWith(color: AppColors.current.greyscale600)),
        ],
      ),
    );
  }

  Widget _divider() =>
      Container(width: 1, height: 36, color: AppColors.current.greyscale200);
}
