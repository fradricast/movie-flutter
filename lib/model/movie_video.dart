class MovieVideo {
  final String id;
  final String name;
  final String key;
  final String site;
  final int size;
  final String type;
  final bool official;
  final DateTime? publishedAt;

  const MovieVideo({
    required this.id,
    required this.name,
    required this.key,
    required this.site,
    this.size = 0,
    this.type = '',
    this.official = false,
    this.publishedAt,
  });

  factory MovieVideo.fromJson(Map<String, dynamic> json) {
    final rawSize = json['size'];
    return MovieVideo(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString().trim(),
      key: (json['key'] ?? '').toString().trim(),
      site: (json['site'] ?? '').toString().trim(),
      size: rawSize is int
          ? rawSize
          : int.tryParse(rawSize?.toString() ?? '') ?? 0,
      type: (json['type'] ?? '').toString().trim(),
      official: json['official'] == true,
      publishedAt: json['published_at'] != null
          ? DateTime.tryParse(json['published_at'].toString())
          : null,
    );
  }

  bool get isYoutube => site.toLowerCase() == 'youtube' && key.isNotEmpty;

  bool get isTrailer => type.toLowerCase() == 'trailer';

  bool get isTeaser => type.toLowerCase() == 'teaser';

  String get thumbnailUrl => 'https://img.youtube.com/vi/$key/hqdefault.jpg';

  String get youtubeWatchUrl => 'https://www.youtube.com/watch?v=$key';

  static MovieVideo? selectPrimaryTrailer(List<MovieVideo> videos) {
    final yt = videos.where((v) => v.isYoutube).toList(growable: false);
    if (yt.isEmpty) return null;

    int priority(MovieVideo v) {
      if (v.isTrailer && v.official) return 0;
      if (v.isTrailer) return 1;
      if (v.isTeaser && v.official) return 2;
      if (v.isTeaser) return 3;
      return 4;
    }

    final sorted = List<MovieVideo>.from(yt)
      ..sort((a, b) => priority(a).compareTo(priority(b)));
    return sorted.first;
  }
}
