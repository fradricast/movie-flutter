import 'package:movies_test/model/tmdb_configuration.dart';

class TmdbImageHelper {
  TmdbConfiguration _config;

  TmdbImageHelper._([TmdbConfiguration? config])
      : _config = config ?? TmdbConfiguration.fallback();

  static final TmdbImageHelper instance = TmdbImageHelper._();
  factory TmdbImageHelper.withConfig(TmdbConfiguration config) =>
      TmdbImageHelper._(config);

  TmdbConfiguration get configuration => _config;

  void updateConfig(TmdbConfiguration config) {
    _config = config;
  }

  String? posterUrl(String? path, {String preferredSize = 'w500'}) {
    return _buildImageUrl(
      path,
      availableSizes: _config.images.posterSizes,
      preferredSize: preferredSize,
    );
  }

  String? backdropUrl(String? path, {String preferredSize = 'w780'}) {
    return _buildImageUrl(
      path,
      availableSizes: _config.images.backdropSizes,
      preferredSize: preferredSize,
    );
  }

  String? avatarUrl(String? path, {String preferredSize = 'w185'}) {
    if (path == null) return null;
    final trimmed = path.trim();
    if (trimmed.isEmpty) return null;

    if (trimmed.startsWith('/http://') || trimmed.startsWith('/https://')) {
      return trimmed.substring(1);
    }
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }

    return _buildImageUrl(
      trimmed,
      availableSizes: _config.images.profileSizes,
      preferredSize: preferredSize,
    );
  }

  String? _buildImageUrl(
    String? path, {
    required List<String> availableSizes,
    required String preferredSize,
  }) {
    if (path == null) return null;
    final trimmed = path.trim();
    if (trimmed.isEmpty) return null;

    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }

    final base = _normalizeBaseUrl(_config.images.secureBaseUrl);
    final size = _pickSize(availableSizes, preferredSize);
    final normalizedPath = trimmed.startsWith('/') ? trimmed : '/$trimmed';
    return '$base$size$normalizedPath';
  }

  String _normalizeBaseUrl(String baseUrl) {
    final trimmed = baseUrl.trim();
    if (trimmed.isEmpty) return 'https://image.tmdb.org/t/p/';
    return trimmed.endsWith('/') ? trimmed : '$trimmed/';
  }

  String _pickSize(List<String> available, String preferred) {
    if (available.contains(preferred)) return preferred;
    if (available.contains('original')) return 'original';
    if (available.isNotEmpty) return available.last;
    return preferred;
  }
}
