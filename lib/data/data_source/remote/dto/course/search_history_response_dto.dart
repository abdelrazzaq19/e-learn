class SearchHistoryResponseDto {
  const SearchHistoryResponseDto({
    this.id,
    this.keyword,
    this.searchedAt,
  });

  final String? id;
  final String? keyword;
  final DateTime? searchedAt;

  factory SearchHistoryResponseDto.fromJson(Map<String, Object?> json) {
    return SearchHistoryResponseDto(
      id: json['id'] as String?,
      keyword: json['keyword'] as String?,
      searchedAt: json['searchedAt'] == null
          ? null
          : DateTime.tryParse(json['searchedAt'] as String),
    );
  }

  Map<String, Object?> toJson() {
    return {
      'id': id,
      'keyword': keyword,
      'searchedAt': searchedAt?.toIso8601String(),
    };
  }
}
