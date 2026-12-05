class ReviewEntity {
  final String id;
  final String courseId;
  final String userId;
  final double rating;
  final String comment;
  final String createdAt;
  final String reviewerName;
  final String reviewerAvatar;

  ReviewEntity({
    required this.id,
    required this.courseId,
    required this.userId,
    required this.rating,
    required this.comment,
    required this.createdAt,
    this.reviewerName = '',
    this.reviewerAvatar = '',
  });
}
