import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc_template/data/local/local_auth_service.dart';
import 'package:flutter_bloc_template/domain/entity/course/course_entity.dart';
import 'package:shared_preferences/shared_preferences.dart';

class EnrolledCourse {
  EnrolledCourse({
    required this.id,
    required this.title,
    required this.category,
    required this.image,
    required this.totalLessons,
    this.price = 0,
    Set<String>? completedLessonIds,
    DateTime? enrolledAt,
  })  : completedLessonIds = completedLessonIds ?? <String>{},
        enrolledAt = enrolledAt ?? DateTime.now();

  final String id;
  final String title;
  final String category;
  final String image;
  int totalLessons;

  /// Harga saat kursus diambil. 0 berarti tidak tercatat (data lama).
  final int price;
  final Set<String> completedLessonIds;
  final DateTime enrolledAt;

  int get completedCount => completedLessonIds.length;

  double get progress =>
      totalLessons <= 0 ? 0 : (completedCount / totalLessons).clamp(0.0, 1.0);

  bool get isCompleted => totalLessons > 0 && completedCount >= totalLessons;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'image': image,
        'totalLessons': totalLessons,
        'price': price,
        'completed': completedLessonIds.toList(),
        'enrolledAt': enrolledAt.toIso8601String(),
      };

  factory EnrolledCourse.fromJson(Map<String, dynamic> json) => EnrolledCourse(
        id: (json['id'] ?? '') as String,
        title: (json['title'] ?? '') as String,
        category: (json['category'] ?? '') as String,
        image: (json['image'] ?? '') as String,
        totalLessons: (json['totalLessons'] ?? 0) as int,
        price: ((json['price'] ?? 0) as num).toInt(),
        completedLessonIds: ((json['completed'] ?? const []) as List)
            .map((e) => e.toString())
            .toSet(),
        enrolledAt: DateTime.tryParse((json['enrolledAt'] ?? '') as String),
      );
}

/// Keeps track (per account, on this device) of enrolled courses and the
/// lessons the learner has finished.
class EnrollmentService extends ChangeNotifier {
  EnrollmentService._();

  static final EnrollmentService instance = EnrollmentService._();

  /// Every lesson plays this sample video (the backend only provides metadata).
  static const sampleVideoUrl =
      'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4';

  late SharedPreferences _prefs;
  bool _loaded = false;
  String? _loadedKey;
  List<EnrolledCourse> _items = [];
  Set<String> _activityDays = <String>{};
  String? _pendingCourseId;
  String? _pendingLessonId;

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    _loaded = true;
    _reloadIfNeeded();
  }

  String get _storageKey =>
      'enrollments_${LocalAuthService.instance.currentUser?.id ?? 'guest'}';

  String get _activityKey =>
      'activity_${LocalAuthService.instance.currentUser?.id ?? 'guest'}';

  void _reloadIfNeeded() {
    if (!_loaded) return;
    final key = _storageKey;
    if (_loadedKey == key) return;
    _loadedKey = key;
    _items = [];
    _activityDays =
        (_prefs.getStringList(_activityKey) ?? const <String>[]).toSet();
    final raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) return;
    try {
      final list = jsonDecode(raw) as List;
      _items = list
          .map((e) =>
              EnrolledCourse.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      _items = [];
    }
  }

  List<EnrolledCourse> get all {
    _reloadIfNeeded();
    return List.unmodifiable(_items);
  }

  List<EnrolledCourse> get ongoing => all.where((e) => !e.isCompleted).toList();

  List<EnrolledCourse> get completed =>
      all.where((e) => e.isCompleted).toList();

  EnrolledCourse? byId(String id) {
    for (final item in all) {
      if (item.id == id) return item;
    }
    return null;
  }

  bool isEnrolled(String id) => byId(id) != null;

  bool isLessonDone(String courseId, String lessonId) =>
      byId(courseId)?.completedLessonIds.contains(lessonId) ?? false;

  Future<void> enroll(CourseEntity course, {required int totalLessons}) async {
    if (isEnrolled(course.id)) return;
    _items.insert(
      0,
      EnrolledCourse(
        id: course.id,
        title: course.title,
        category: course.category,
        image: course.image,
        totalLessons: totalLessons,
        price: course.price,
      ),
    );
    await _persist();
  }

  /// Remember which lesson is about to be played so the player can report
  /// completion without changing its route arguments.
  void startLesson(String courseId, String lessonId) {
    _pendingCourseId = courseId;
    _pendingLessonId = lessonId;
  }

  Future<void> completePendingLesson() async {
    final courseId = _pendingCourseId;
    final lessonId = _pendingLessonId;
    if (courseId == null || lessonId == null) return;
    final course = byId(courseId);
    if (course == null) return;
    if (course.completedLessonIds.add(lessonId)) {
      _activityDays.add(_dayKey(DateTime.now()));
      await _prefs.setStringList(_activityKey, _activityDays.toList());
      await _persist();
    }
  }

  // ---------------------------------------------------------------------------
  // Statistik belajar
  // ---------------------------------------------------------------------------

  static String _dayKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// Total pelajaran yang sudah diselesaikan di semua kursus.
  int get totalLessonsDone =>
      all.fold<int>(0, (sum, e) => sum + e.completedCount);

  /// Jumlah kursus yang seluruh pelajarannya sudah selesai.
  int get completedCourseCount => completed.length;

  /// True kalau pada [day] ada minimal satu pelajaran yang diselesaikan.
  bool wasActiveOn(DateTime day) {
    _reloadIfNeeded();
    return _activityDays.contains(_dayKey(day));
  }

  /// Berapa hari berturut-turut pengguna belajar. Streak tetap hidup kalau
  /// hari ini belum belajar tetapi kemarin sudah.
  int get currentStreak {
    _reloadIfNeeded();
    var day = DateTime.now();
    if (!_activityDays.contains(_dayKey(day))) {
      day = day.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (_activityDays.contains(_dayKey(day))) {
      streak++;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }

  /// Menyamakan jumlah pelajaran kursus yang sudah di-enroll dengan data terbaru.
  /// Memperbaiki kursus yang tersimpan dengan total 0 karena daftar pelajaran
  /// belum sempat dimuat saat pengguna menekan Enroll.
  Future<void> syncTotalLessons(String courseId, int total) async {
    final course = byId(courseId);
    if (course == null || total <= 0 || course.totalLessons == total) return;
    course.totalLessons = total;
    await _persist();
  }

  /// Menghapus semua data belajar milik akun [uid] dari perangkat ini.
  Future<void> deleteDataFor(String uid) async {
    if (!_loaded) return;
    await _prefs.remove('enrollments_$uid');
    await _prefs.remove('activity_$uid');
    _loadedKey = null;
    _items = [];
    _activityDays = <String>{};
    notifyListeners();
  }

  Future<void> _persist() async {
    await _prefs.setString(
        _storageKey, jsonEncode(_items.map((e) => e.toJson()).toList()));
    notifyListeners();
  }
}
