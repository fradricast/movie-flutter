class TmdbConfiguration {
  final TmdbImagesConfig images;
  final List<String> changeKeys;

  const TmdbConfiguration({
    required this.images,
    this.changeKeys = const [],
  });

  factory TmdbConfiguration.fromJson(Map<String, dynamic> json) {
    final imagesMap = json['images'];
    return TmdbConfiguration(
      images: imagesMap is Map<String, dynamic>
          ? TmdbImagesConfig.fromJson(imagesMap)
          : TmdbImagesConfig.fallback(),
      changeKeys: _parseStringList(json['change_keys']),
    );
  }

  factory TmdbConfiguration.fallback() => TmdbConfiguration(
        images: TmdbImagesConfig.fallback(),
      );
}

class TmdbImagesConfig {
  final String baseUrl;
  final String secureBaseUrl;
  final List<String> backdropSizes;
  final List<String> logoSizes;
  final List<String> posterSizes;
  final List<String> profileSizes;
  final List<String> stillSizes;

  const TmdbImagesConfig({
    required this.baseUrl,
    required this.secureBaseUrl,
    required this.backdropSizes,
    required this.logoSizes,
    required this.posterSizes,
    required this.profileSizes,
    required this.stillSizes,
  });

  factory TmdbImagesConfig.fromJson(Map<String, dynamic> json) {
    final rawBase = (json['base_url'] ?? '').toString().trim();
    final rawSecure = (json['secure_base_url'] ?? '').toString().trim();
    return TmdbImagesConfig(
      baseUrl: rawBase.isNotEmpty ? rawBase : 'http://image.tmdb.org/t/p/',
      secureBaseUrl:
          rawSecure.isNotEmpty ? rawSecure : 'https://image.tmdb.org/t/p/',
      backdropSizes: _parseStringList(
        json['backdrop_sizes'],
        fallback: const ['w300', 'w780', 'w1280', 'original'],
      ),
      logoSizes: _parseStringList(
        json['logo_sizes'],
        fallback: const ['w185', 'w500', 'original'],
      ),
      posterSizes: _parseStringList(
        json['poster_sizes'],
        fallback: const ['w185', 'w342', 'w500', 'w780', 'original'],
      ),
      profileSizes: _parseStringList(
        json['profile_sizes'],
        fallback: const ['w45', 'w185', 'h632', 'original'],
      ),
      stillSizes: _parseStringList(
        json['still_sizes'],
        fallback: const ['w185', 'w300', 'original'],
      ),
    );
  }

  factory TmdbImagesConfig.fallback() => const TmdbImagesConfig(
        baseUrl: 'http://image.tmdb.org/t/p/',
        secureBaseUrl: 'https://image.tmdb.org/t/p/',
        backdropSizes: ['w300', 'w780', 'w1280', 'original'],
        logoSizes: ['w185', 'w300', 'w500', 'original'],
        posterSizes: ['w185', 'w342', 'w500', 'w780', 'original'],
        profileSizes: ['w45', 'w185', 'h632', 'original'],
        stillSizes: ['w185', 'w300', 'original'],
      );
}

List<String> _parseStringList(
  dynamic raw, {
  List<String> fallback = const [],
}) {
  if (raw is! List) return fallback;
  final list = raw
      .where((e) => e != null && e.toString().trim().isNotEmpty)
      .map((e) => e.toString())
      .toList(growable: false);
  return list.isEmpty ? fallback : list;
}
