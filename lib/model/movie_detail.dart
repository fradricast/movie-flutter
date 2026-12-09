import 'genre.dart';

class MovieDetail {
  final int id;
  final String title;
  final String originalTitle;
  final String tagline;
  final String overview;
  final String? posterPath;
  final String? backdropPath;
  final String releaseDate;
  final int? runtime;
  final double voteAverage;
  final int voteCount;
  final String status;
  final int budget;
  final int revenue;
  final String originalLanguage;
  final List<Genre> genres;
  final List<ProductionCompany> productionCompanies;
  final List<SpokenLanguage> spokenLanguages;
  final String? homepage;

  const MovieDetail({
    required this.id,
    required this.title,
    this.originalTitle = '',
    this.tagline = '',
    this.overview = '',
    this.posterPath,
    this.backdropPath,
    this.releaseDate = '',
    this.runtime,
    this.voteAverage = 0.0,
    this.voteCount = 0,
    this.status = '',
    this.budget = 0,
    this.revenue = 0,
    this.originalLanguage = '',
    this.genres = const [],
    this.productionCompanies = const [],
    this.spokenLanguages = const [],
    this.homepage,
  });

  factory MovieDetail.fromJson(Map<String, dynamic> json) {
    final rawTitle =
        (json['title'] ?? json['original_title'] ?? '').toString().trim();
    final rawRuntime = json['runtime'];
    final runtimeInt = rawRuntime is int
        ? rawRuntime
        : int.tryParse(rawRuntime?.toString() ?? '');

    return MovieDetail(
      id: _toInt(json['id']),
      title: rawTitle.isNotEmpty ? rawTitle : 'Untitled',
      originalTitle: (json['original_title'] ?? '').toString(),
      tagline: (json['tagline'] ?? '').toString().trim(),
      overview: (json['overview'] ?? '').toString().trim(),
      posterPath: _nullableString(json['poster_path']),
      backdropPath: _nullableString(json['backdrop_path']),
      releaseDate: (json['release_date'] ?? '').toString().trim(),
      runtime: (runtimeInt != null && runtimeInt > 0) ? runtimeInt : null,
      voteAverage: _toDouble(json['vote_average']),
      voteCount: _toInt(json['vote_count']),
      status: (json['status'] ?? '').toString().trim(),
      budget: _toInt(json['budget']),
      revenue: _toInt(json['revenue']),
      originalLanguage: (json['original_language'] ?? '').toString().trim(),
      genres: _parseList(json['genres'], Genre.fromJson),
      productionCompanies:
          _parseList(json['production_companies'], ProductionCompany.fromJson),
      spokenLanguages:
          _parseList(json['spoken_languages'], SpokenLanguage.fromJson),
      homepage: _nullableString(json['homepage']),
    );
  }

  String? get formattedRuntime {
    final minutes = runtime;
    if (minutes == null || minutes <= 0) return null;
    final hours = minutes ~/ 60;
    final mins = minutes % 60;
    if (hours == 0) return '${mins}m';
    if (mins == 0) return '${hours}h';
    return '${hours}h ${mins}m';
  }

  String? get releaseYear {
    if (releaseDate.length >= 4 &&
        int.tryParse(releaseDate.substring(0, 4)) != null) {
      return releaseDate.substring(0, 4);
    }
    return null;
  }

  String? get formattedBudget => _formatCurrency(budget);

  String? get formattedRevenue => _formatCurrency(revenue);

  static String? _formatCurrency(int amount) {
    if (amount <= 0) return null;
    if (amount >= 1000000000) {
      return '\$${(amount / 1000000000).toStringAsFixed(2)}B';
    }
    if (amount >= 1000000) {
      return '\$${(amount / 1000000).toStringAsFixed(1)}M';
    }
    if (amount >= 1000) {
      return '\$${(amount / 1000).toStringAsFixed(0)}K';
    }
    return '\$$amount';
  }
}

class ProductionCompany {
  final int id;
  final String name;
  final String? logoPath;
  final String originCountry;

  const ProductionCompany({
    required this.id,
    required this.name,
    this.logoPath,
    this.originCountry = '',
  });

  factory ProductionCompany.fromJson(Map<String, dynamic> json) =>
      ProductionCompany(
        id: _toInt(json['id']),
        name: (json['name'] ?? '').toString().trim(),
        logoPath: _nullableString(json['logo_path']),
        originCountry: (json['origin_country'] ?? '').toString(),
      );
}

class SpokenLanguage {
  final String englishName;
  final String iso6391;
  final String name;

  const SpokenLanguage({
    required this.englishName,
    required this.iso6391,
    required this.name,
  });

  factory SpokenLanguage.fromJson(Map<String, dynamic> json) => SpokenLanguage(
        englishName: (json['english_name'] ?? '').toString().trim(),
        iso6391: (json['iso_639_1'] ?? '').toString().trim(),
        name: (json['name'] ?? '').toString().trim(),
      );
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

List<T> _parseList<T>(
  dynamic raw,
  T Function(Map<String, dynamic>) mapper,
) {
  if (raw is! List) return const [];
  return raw
      .whereType<Map<String, dynamic>>()
      .map(mapper)
      .toList(growable: false);
}
