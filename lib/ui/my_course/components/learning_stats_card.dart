import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_colors.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_text_styles.dart';
import 'package:flutter_bloc_template/data/local/enrollment_service.dart';
import 'package:gap/gap.dart';

/// Kartu ringkasan belajar: streak harian, total pelajaran selesai,
/// kursus selesai, dan aktivitas 7 hari terakhir.
class LearningStatsCard extends StatelessWidget {
  const LearningStatsCard(
      {super.key, this.margin = const EdgeInsets.fromLTRB(20, 16, 20, 0)});

  final EdgeInsetsGeometry margin;

  static const _dayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    final service = EnrollmentService.instance;
    final streak = service.currentStreak;
    final today = DateTime.now();
    // 7 hari terakhir, dari 6 hari lalu sampai hari ini.
    final days = List<DateTime>.generate(
        7, (i) => today.subtract(Duration(days: 6 - i)));

    return Container(
      margin: margin,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.current.otherWhite,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.current.greyscale200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _stat(
                icon: Icons.local_fire_department_rounded,
                value: '$streak',
                label: 'Day streak',
              ),
              _stat(
                icon: Icons.check_circle_outline_rounded,
                value: '${service.totalLessonsDone}',
                label: 'Lessons done',
              ),
              _stat(
                icon: Icons.workspace_premium_outlined,
                value: '${service.completedCourseCount}',
                label: 'Courses done',
              ),
            ],
          ),
          const Gap(14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: days.map((d) {
              final active = service.wasActiveOn(d);
              final isToday = d.day == today.day &&
                  d.month == today.month &&
                  d.year == today.year;
              return Column(
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: active
                          ? AppColors.current.primary500
                          : AppColors.current.greyscale200,
                      border: isToday
                          ? Border.all(
                              color: AppColors.current.primary500, width: 2)
                          : null,
                    ),
                    child: active
                        ? const Icon(Icons.check_rounded,
                            size: 18, color: Colors.white)
                        : null,
                  ),
                  const Gap(4),
                  Text(
                    _dayLabels[d.weekday - 1],
                    style: AppTextStyles.bodySmallSemiBold
                        .copyWith(color: AppColors.current.greyscale600),
                  ),
                ],
              );
            }).toList(),
          ),
          const Gap(10),
          Text(
            streak == 0
                ? 'Finish a lesson today to start your streak.'
                : 'Keep going, finish one lesson a day to keep your streak alive.',
            style: AppTextStyles.bodyMedium
                .copyWith(color: AppColors.current.greyscale600),
          ),
        ],
      ),
    );
  }

  Widget _stat(
      {required IconData icon, required String value, required String label}) {
    return Expanded(
      child: Column(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
                color: AppColors.current.primary100, shape: BoxShape.circle),
            child: Icon(icon, color: AppColors.current.primary500, size: 24),
          ),
          const Gap(6),
          Text(value, style: AppTextStyles.h5Bold),
          Text(label,
              style: AppTextStyles.bodySmallSemiBold
                  .copyWith(color: AppColors.current.greyscale600)),
        ],
      ),
    );
  }
}
