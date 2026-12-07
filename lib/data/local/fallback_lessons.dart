import 'package:flutter_bloc_template/data/local/enrollment_service.dart';
import 'package:flutter_bloc_template/domain/entity/course/lesson_entity.dart';

/// Lesson cadangan untuk course dari API yang tidak mengirim daftar lesson.
/// Judulnya menyesuaikan kategori course. Ganti dengan data asli dari
/// backend kalau sudah tersedia.
abstract final class FallbackLessons {
  static const _intro = 'Pengenalan dan gambaran materi';
  static const _outro = 'Proyek akhir dan langkah selanjutnya';

  static const _programming = [
    'Menyiapkan lingkungan belajar',
    'Konsep dasar dan sintaks',
    'Struktur data dan logika program',
    'Membangun fitur pertama',
    'Debugging dan praktik terbaik',
  ];

  static const _design = [
    'Prinsip dasar desain',
    'Warna, tipografi, dan tata letak',
    'Membuat wireframe',
    'Merancang tampilan akhir',
    'Prototype dan umpan balik',
  ];

  static const _marketing = [
    'Mengenal target audiens',
    'Menyusun strategi dan tujuan',
    'Membuat konten yang menarik',
    'Menjalankan kampanye',
    'Mengukur dan mengevaluasi hasil',
  ];

  static const _business = [
    'Memvalidasi ide bisnis',
    'Riset pasar dan pesaing',
    'Menyusun model bisnis',
    'Mengelola keuangan dasar',
    'Strategi bertumbuh',
  ];

  static const _dataScience = [
    'Mengenal data dan alur analisis',
    'Membersihkan dan menyiapkan data',
    'Eksplorasi dan visualisasi data',
    'Membangun analisis atau model',
    'Menyampaikan temuan dengan jelas',
  ];

  static const _generic = [
    'Konsep dasar yang perlu dipahami',
    'Langkah awal praktik',
    'Studi kasus dan contoh nyata',
    'Latihan mandiri',
    'Tips dan kesalahan umum',
  ];

  static List<String> _middleFor(String category) {
    switch (category.trim().toLowerCase()) {
      case 'programming':
      case 'engineering':
        return _programming;
      case 'design':
        return _design;
      case 'marketing':
        return _marketing;
      case 'business':
        return _business;
      case 'data science':
        return _dataScience;
      default:
        return _generic;
    }
  }

  static List<LessonEntity> forCourse({
    required String courseId,
    String category = '',
  }) {
    final titles = [_intro, ..._middleFor(category), _outro];
    return List<LessonEntity>.generate(titles.length, (i) {
      return LessonEntity(
        id: '$courseId-l${i + 1}',
        title: titles[i],
        duration: 6 + ((i * 7 + courseId.length) % 15),
        videoUrl: EnrollmentService.sampleVideoUrl,
        isFree: i == 0,
      );
    });
  }
}
