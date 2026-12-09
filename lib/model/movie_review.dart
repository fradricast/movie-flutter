class MovieReview {
  final String id;
  final String author;
  final ReviewAuthorDetails authorDetails;
  final String content;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? url;

  const MovieReview({
    required this.id,
    required this.author,
    required this.authorDetails,
    required this.content,
    this.createdAt,
    this.updatedAt,
    this.url,
  });

  factory MovieReview.fromJson(Map<String, dynamic> json) {
    final detailsMap = json['author_details'];
    return MovieReview(
      id: (json['id'] ?? '').toString(),
      author: (json['author'] ?? '').toString().trim(),
      authorDetails: detailsMap is Map<String, dynamic>
          ? ReviewAuthorDetails.fromJson(detailsMap)
          : const ReviewAuthorDetails(),
      content: (json['content'] ?? '').toString().trim(),
      createdAt: _parseDate(json['created_at']),
      updatedAt: _parseDate(json['updated_at']),
      url: _nullableString(json['url']),
    );
  }

  String get displayName {
    if (author.isNotEmpty) return author;
    if (authorDetails.name.isNotEmpty) return authorDetails.name;
    if (authorDetails.username.isNotEmpty) return authorDetails.username;
    return 'Anonymous';
  }
}

class ReviewAuthorDetails {
  final String name;
  final String username;
  final String? avatarPath;
  final double? rating;

  const ReviewAuthorDetails({
    this.name = '',
    this.username = '',
    this.avatarPath,
    this.rating,
  });

  factory ReviewAuthorDetails.fromJson(Map<String, dynamic> json) {
    final rawRating = json['rating'];
    final ratingVal = rawRating is num
        ? rawRating.toDouble()
        : double.tryParse(rawRating?.toString() ?? '');
    return ReviewAuthorDetails(
      name: (json['name'] ?? '').toString().trim(),
      username: (json['username'] ?? '').toString().trim(),
      avatarPath: _nullableString(json['avatar_path']),
      rating: ratingVal,
    );
  }
}

DateTime? _parseDate(dynamic raw) {
  if (raw == null) return null;
  return DateTime.tryParse(raw.toString());
}

String? _nullableString(dynamic val) {
  if (val == null) return null;
  final s = val.toString().trim();
  return s.isEmpty ? null : s;
}
