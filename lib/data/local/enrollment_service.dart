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
    Set<String>? completedLessonIds,
    DateTime? enrolledAt,
  })  : completedLessonIds = completedLessonIds ?? <String>{},
        enrolledAt = enrolledAt ?? DateTime.now();

  final String id;
  final String title;
  final String category;
  final String image;
  int totalLessons;
  final Set<String> completedLessonIds;
  final DateTime enrolledAt;

  int get completedCount => completedLessonIds.length;

  double get progress => totalLessons <= 0 ? 0 : (completedCount / totalLessons).clamp(0.0, 1.0);

  bool get isCompleted => totalLessons > 0 && completedCount >= totalLessons;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'image': image,
        'totalLessons': totalLessons,
        'completed': completedLessonIds.toList(),
        'enrolledAt': enrolledAt.toIso8601String(),
      };

  factory EnrolledCourse.fromJson(Map<String, dynamic> json) => EnrolledCourse(
        id: (json['id'] ?? '') as String,
        title: (json['title'] ?? '') as String,
        category: (json['category'] ?? '') as String,
        image: (json['image'] ?? '') as String,
        totalLessons: (json['totalLessons'] ?? 0) as int,
        completedLessonIds: ((json['completed'] ?? const []) as List).map((e) => e.toString()).toSet(),
        enrolledAt: DateTime.tryParse((json['enrolledAt'] ?? '') as String),
      );
}

/// Keeps track (per account, on this device) of enrolled courses and the
/// lessons the learner has finished.
class EnrollmentService extends ChangeNotifier {
  EnrollmentService._();

  static final EnrollmentService instance = EnrollmentService._();

  /// Every lesson plays this sample video (the backend only provides metadata).
  static const sampleVideoUrl = 'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4';

  late SharedPreferences _prefs;
  bool _loaded = false;
  String? _loadedKey;
  List<EnrolledCourse> _items = [];
  String? _pendingCourseId;
  String? _pendingLessonId;

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    _loaded = true;
    _reloadIfNeeded();
  }

  String get _storageKey => 'enrollments_${LocalAuthService.instance.currentUser?.id ?? 'guest'}';

  void _reloadIfNeeded() {
    if (!_loaded) return;
    final key = _storageKey;
    if (_loadedKey == key) return;
    _loadedKey = key;
    _items = [];
    final raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) return;
    try {
      final list = jsonDecode(raw) as List;
      _items = list.map((e) => EnrolledCourse.fromJson(Map<String, dynamic>.from(e as Map))).toList();
    } catch (_) {
      _items = [];
    }
  }

  List<EnrolledCourse> get all {
    _reloadIfNeeded();
    return List.unmodifiable(_items);
  }

  List<EnrolledCourse> get ongoing => all.where((e) => !e.isCompleted).toList();

  List<EnrolledCourse> get completed => all.where((e) => e.isCompleted).toList();

  EnrolledCourse? byId(String id) {
    for (final item in all) {
      if (item.id == id) return item;
    }
    return null;
  }

  bool isEnrolled(String id) => byId(id) != null;

  bool isLessonDone(String courseId, String lessonId) => byId(courseId)?.completedLessonIds.contains(lessonId) ?? false;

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
      await _persist();
    }
  }

  Future<void> _persist() async {
    await _prefs.setString(_storageKey, jsonEncode(_items.map((e) => e.toJson()).toList()));
    notifyListeners();
  }
}
