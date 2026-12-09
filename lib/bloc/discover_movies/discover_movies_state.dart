import 'package:movies_test/model/model.dart';

enum MovieSortOption {
  popularity('popularity.desc', 'Popular'),
  topRated('vote_average.desc', 'Top Rated'),
  newest('primary_release_date.desc', 'Newest'),
  mostVoted('vote_count.desc', 'Most Voted');

  final String apiValue;
  final String label;

  const MovieSortOption(this.apiValue, this.label);
}

abstract class DiscoverMoviesState {
  final List<Movie> movies;
  final int currentPage;
  final int totalPages;
  final int totalResults;
  final bool hasMore;
  final bool isLoadingMore;
  final String? loadMoreError;
  final String? errorMessage;
  final MovieSortOption sortOption;
  final int genreId;

  const DiscoverMoviesState({
    this.movies = const [],
    this.currentPage = 0,
    this.totalPages = 1,
    this.totalResults = 0,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.loadMoreError,
    this.errorMessage,
    this.sortOption = MovieSortOption.popularity,
    this.genreId = 0,
  });
}

class DiscoverMoviesInit extends DiscoverMoviesState {
  const DiscoverMoviesInit();
}

class DiscoverMoviesLoading extends DiscoverMoviesState {
  const DiscoverMoviesLoading({
    super.genreId,
    super.sortOption,
  });
}

class DiscoverMoviesSuccess extends DiscoverMoviesState {
  const DiscoverMoviesSuccess({
    required super.movies,
    required super.currentPage,
    required super.totalPages,
    required super.totalResults,
    required super.hasMore,
    required super.sortOption,
    required super.genreId,
    super.isLoadingMore,
    super.loadMoreError,
  });

  DiscoverMoviesSuccess copyWith({
    List<Movie>? movies,
    int? currentPage,
    int? totalPages,
    int? totalResults,
    bool? hasMore,
    bool? isLoadingMore,
    String? loadMoreError,
    bool clearLoadMoreError = false,
    MovieSortOption? sortOption,
    int? genreId,
  }) {
    return DiscoverMoviesSuccess(
      movies: movies ?? this.movies,
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      totalResults: totalResults ?? this.totalResults,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      loadMoreError:
          clearLoadMoreError ? null : (loadMoreError ?? this.loadMoreError),
      sortOption: sortOption ?? this.sortOption,
      genreId: genreId ?? this.genreId,
    );
  }
}

class DiscoverMoviesEmpty extends DiscoverMoviesState {
  const DiscoverMoviesEmpty({
    super.currentPage = 1,
    super.totalPages = 1,
    super.totalResults = 0,
    super.sortOption,
    super.genreId,
  });
}

class DiscoverMoviesFailed extends DiscoverMoviesState {
  const DiscoverMoviesFailed({
    super.errorMessage,
    super.sortOption,
    super.genreId,
  });
}
