class Movie {
  final int id;
  final String title;
  final String originalTitle;
  final String overview;
  final String? posterPath;
  final String? backdropPath;
  final String releaseDate;
  final double voteAverage;
  final int voteCount;
  final double popularity;
  final List<int> genreIds;
  final String originalLanguage;

  const Movie({
    required this.id,
    required this.title,
    this.originalTitle = '',
    this.overview = '',
    this.posterPath,
    this.backdropPath,
    this.releaseDate = '',
    this.voteAverage = 0.0,
    this.voteCount = 0,
    this.popularity = 0.0,
    this.genreIds = const [],
    this.originalLanguage = '',
  });

  factory Movie.fromJson(Map<String, dynamic> json) {
    final rawGenreIds = json['genre_ids'];
    final parsedGenreIds = rawGenreIds is List
        ? rawGenreIds
            .map((e) => e is int ? e : int.tryParse(e?.toString() ?? ''))
            .whereType<int>()
            .toList(growable: false)
        : const <int>[];

    final rawTitle =
        (json['title'] ?? json['original_title'] ?? '').toString().trim();

    return Movie(
      id: _toInt(json['id']),
      title: rawTitle.isNotEmpty ? rawTitle : 'Untitled',
      originalTitle: (json['original_title'] ?? '').toString(),
      overview: (json['overview'] ?? '').toString(),
      posterPath: _nullableString(json['poster_path']),
      backdropPath: _nullableString(json['backdrop_path']),
      releaseDate: (json['release_date'] ?? '').toString(),
      voteAverage: _toDouble(json['vote_average']),
      voteCount: _toInt(json['vote_count']),
      popularity: _toDouble(json['popularity']),
      genreIds: parsedGenreIds,
      originalLanguage: (json['original_language'] ?? '').toString(),
    );
  }

  String? get releaseYear {
    final trimmed = releaseDate.trim();
    if (trimmed.length >= 4 && int.tryParse(trimmed.substring(0, 4)) != null) {
      return trimmed.substring(0, 4);
    }
    return null;
  }
}

int _toInt(dynamic val) {
  if (val is int) return val;
  if (val is num) return val.toInt();
  return int.tryParse(val?.toString() ?? '') ?? 0;
}

double _toDouble(dynamic val) {
  if (val is double) return val;
  if (val is num) return val.toDouble();
  return double.tryParse(val?.toString() ?? '') ?? 0.0;
}

String? _nullableString(dynamic val) {
  if (val == null) return null;
  final s = val.toString().trim();
  return s.isEmpty ? null : s;
}
