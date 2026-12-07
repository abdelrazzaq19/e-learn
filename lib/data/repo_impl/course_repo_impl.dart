import 'dart:async';

import 'package:flutter_bloc_template/base/helper/result.dart';
import 'package:flutter_bloc_template/base/repo/base_repo.dart';
import 'package:flutter_bloc_template/data/data_source/remote/service/course_service.dart';
import 'package:flutter_bloc_template/data/local/course_catalog.dart';
import 'package:flutter_bloc_template/data/local/fallback_lessons.dart';
import 'package:flutter_bloc_template/data/mapper/course/category_mapper.dart';
import 'package:flutter_bloc_template/data/mapper/course/course_mapper.dart';
import 'package:flutter_bloc_template/data/mapper/course/lesson_mapper.dart';
import 'package:flutter_bloc_template/data/mapper/course/mentor_mapper.dart';
import 'package:flutter_bloc_template/data/mapper/course/promote_mapper.dart';
import 'package:flutter_bloc_template/data/mapper/course/review_mapper.dart';
import 'package:flutter_bloc_template/data/mapper/course/search_history_mapper.dart';
import 'package:flutter_bloc_template/domain/entity/course/category_entity.dart';
import 'package:flutter_bloc_template/domain/entity/course/course_entity.dart';
import 'package:flutter_bloc_template/domain/entity/course/lesson_entity.dart';
import 'package:flutter_bloc_template/domain/entity/course/mentor_entity.dart';
import 'package:flutter_bloc_template/domain/entity/course/promote_entity.dart';
import 'package:flutter_bloc_template/domain/entity/course/review_entity.dart';
import 'package:flutter_bloc_template/domain/entity/course/search_history_entity.dart';
import 'package:flutter_bloc_template/domain/repo/course_repo.dart';
import 'package:flutter_bloc_template/domain/use_case/course/fetch_course_detail_use_case.dart';
import 'package:flutter_bloc_template/domain/use_case/course/toggle_favourite_course_use_case.dart';
import 'package:flutter_bloc_template/domain/use_case/course/watch_favorite_course_stream_use_case.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: CourseRepo)
class CourseRepoImpl extends BaseRepository implements CourseRepo {
  final CourseService _courseService;

  CourseRepoImpl(this._courseService);

  final StreamController<WatchFavoriteCourseStreamOutput>
      _favouriteCourseStreamController = StreamController.broadcast();

  /// Course dari API yang pernah dibuka. Dipakai untuk menentukan kategori
  /// saat membuat lesson cadangan.
  final Map<String, CourseEntity> _apiCourses = {};

  @override
  Future<Result<List<PromoteEntity>>> fetchPromotes() {
    return handleApiCall(
      _courseService.fetchPromotes(),
      mapper: (resp) =>
          resp?.data?.map(PromoteMapper.mapToEntity).toList() ?? [],
    );
  }

  @override
  Future<Result<List<CourseEntity>>> fetchMostPopularCourse() async {
    final remote = await _remoteList<CourseEntity>(
      () => handleApiCall(
        _courseService.fetchMostPopularCourse(),
        mapper: (resp) =>
            resp?.data?.map(CourseMapper.mapToEntity).toList() ??
            <CourseEntity>[],
      ),
    );
    // Kursus bawaan aplikasi selalu ikut tampil, juga saat server tidak bisa dihubungi.
    return Result.ok(<CourseEntity>[...remote, ...CourseCatalog.courses]);
  }

  @override
  Future<Result<List<MentorEntity>>> fetchTopMentors() async {
    final remote = await _remoteList<MentorEntity>(
      () => handleApiCall(
        _courseService.fetchMentors(),
        mapper: (resp) =>
            resp?.data?.map(MentorMapper.mapToEntity).toList() ??
            <MentorEntity>[],
      ),
    );
    return Result.ok(<MentorEntity>[...remote, ...CourseCatalog.mentors]);
  }

  @override
  Future<Result<List<CategoryEntity>>> fetchCategories() async {
    final categories = await _remoteList<CategoryEntity>(
      () => handleApiCall(
        _courseService.fetchCategories(),
        mapper: (resp) =>
            resp?.data?.map(CategoryMapper.mapToEntity).toList() ??
            <CategoryEntity>[],
      ),
    );
    final known = categories.map((c) => c.name.toLowerCase()).toSet();
    // Tambahkan kategori bawaan yang belum ada di server.
    final extra = CourseCatalog.categories
        .where((c) => !known.contains(c.name.toLowerCase()));
    return Result.ok(<CategoryEntity>[...categories, ...extra]);
  }

  @override
  Future<Result<CourseEntity>> fetchCourseDetail(
      CourseDetailRequest req) async {
    final local = CourseCatalog.courseById(req.id);
    if (local != null) return Result.ok(local);
    final result = await handleApiCall(
      _courseService.fetchCourseFromId(req.id),
      mapper: (resp) => CourseMapper.mapToEntity(resp?.data),
    );
    if (result is Ok<CourseEntity>) {
      final course = result.data;
      if (course != null) _apiCourses[req.id] = course;
    }
    return result;
  }

  @override
  Future<Result<List<LessonEntity>>> fetchLessonListFromCourseId(
      String id) async {
    final local = CourseCatalog.lessonsFor(id);
    if (local != null) return Result.ok(local);

    try {
      final result = await handleApiCall(
        _courseService.fetchLessonListFromCourseId(id),
        mapper: (resp) =>
            resp?.data?.map(LessonMapper.mapToEntity).toList() ??
            <LessonEntity>[],
      );
      if (result is Ok<List<LessonEntity>> &&
          (result.data?.isNotEmpty ?? false)) {
        return result;
      }
    } catch (_) {}

    // API tidak mengirim lesson (kosong / gagal): pakai lesson cadangan
    // sesuai kategori course supaya tab Lessons tidak kosong.
    return Result.ok(FallbackLessons.forCourse(
      courseId: id,
      category: _apiCourses[id]?.category ?? '',
    ));
  }

  @override
  Future<Result<List<ReviewEntity>>> fetchReviewListFromCourseId(String id) {
    final local = CourseCatalog.reviewsFor(id);
    if (local != null) return Future.value(Result.ok(local));
    return handleApiCall(
      _courseService.fetchReviewListFromCourseId(id),
      mapper: (resp) =>
          resp?.data?.map(ReviewMapper.mapToEntity).toList() ?? [],
    );
  }

  @override
  Stream<WatchFavoriteCourseStreamOutput> watchFavoriteCourseStream() {
    return _favouriteCourseStreamController.stream;
  }

  @override
  Future<Result<ToggleFavouriteCourseOutput>> toggleFavouriteCourse(
      ToggleFavouriteCourseInput input) async {
    _favouriteCourseStreamController.add(
        WatchFavoriteCourseStreamOutput(id: input.id, isFav: !input.isFav));
    return Result.ok(ToggleFavouriteCourseOutput());
  }

  @override
  Future<Result<List<SearchHistoryEntity>>> fetchSearchHistories() {
    return handleApiCall(
      _courseService.fetchSearchHistory(),
      mapper: (resp) =>
          resp?.data
              ?.map<SearchHistoryEntity>(SearchHistoryMapper.mapToEntity)
              .toList() ??
          [],
    );
  }

  @override
  Future<Result<List<String>>> fetchSearchSuggestions() {
    return handleApiCall(_courseService.fetchSearchSuggestion(),
        mapper: (resp) => resp?.data ?? []);
  }

  /// Isi hasil API kalau berhasil. Kalau server mati atau responsnya gagal,
  /// hasilnya list kosong supaya katalog bawaan tetap tampil.
  Future<List<T>> _remoteList<T>(
      Future<Result<List<T>>> Function() load) async {
    try {
      final result = await load();
      if (result is Ok<List<T>>) return result.data ?? <T>[];
    } catch (_) {}
    return <T>[];
  }
}
