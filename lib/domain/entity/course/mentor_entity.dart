class MentorEntity {
  final String id;
  final String name;
  final String title;
  final String avatarUrl;
  final String bio;
  final double rating;
  final int students;
  final int courses;
  final int experienceYears;
  final List<String> specialties;
  final String location;
  final String education;
  final List<String> languages;

  MentorEntity({
    required this.id,
    required this.name,
    required this.title,
    required this.avatarUrl,
    this.bio = '',
    this.rating = 4.8,
    this.students = 0,
    this.courses = 0,
    this.experienceYears = 5,
    this.specialties = const [],
    this.location = '',
    this.education = '',
    this.languages = const [],
  });

  static MentorEntity defaultValue() =>
      MentorEntity(id: '', name: '', title: '', avatarUrl: '');

  String get initial =>
      name.isEmpty ? '?' : name.trim().substring(0, 1).toUpperCase();
}
