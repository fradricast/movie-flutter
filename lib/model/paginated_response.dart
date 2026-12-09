class PaginatedResponse<T> {
  final int page;
  final int totalPages;
  final int totalResults;
  final List<T> results;

  const PaginatedResponse({
    required this.page,
    required this.totalPages,
    required this.totalResults,
    required this.results,
  });

  bool get hasMore => page < totalPages;

  factory PaginatedResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) itemFromJson,
  ) {
    final rawResults = json['results'];
    final items = rawResults is List
        ? rawResults
            .whereType<Map<String, dynamic>>()
            .map(itemFromJson)
            .toList(growable: false)
        : <T>[];

    final page = _toInt(json['page'], fallback: 1);
    final totalPages = _toInt(json['total_pages'], fallback: 1);
    final totalResults = _toInt(json['total_results'], fallback: items.length);

    return PaginatedResponse<T>(
      page: page,
      totalPages: totalPages,
      totalResults: totalResults,
      results: items,
    );
  }
}

int _toInt(dynamic val, {int fallback = 0}) {
  if (val is int) return val;
  if (val is num) return val.toInt();
  return int.tryParse(val?.toString() ?? '') ?? fallback;
}
