import 'package:movies_test/model/model.dart';

abstract class SearchMoviesState {
  final String query;
  final List<Movie> movies;
  final int currentPage;
  final int totalPages;
  final int totalResults;
  final bool hasMore;
  final bool isLoadingMore;
  final String? loadMoreError;
  final String? errorMessage;

  const SearchMoviesState({
    this.query = '',
    this.movies = const [],
    this.currentPage = 0,
    this.totalPages = 1,
    this.totalResults = 0,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.loadMoreError,
    this.errorMessage,
  });
}

class SearchMoviesInit extends SearchMoviesState {
  const SearchMoviesInit();
}

class SearchMoviesLoading extends SearchMoviesState {
  const SearchMoviesLoading({required super.query});
}

class SearchMoviesSuccess extends SearchMoviesState {
  const SearchMoviesSuccess({
    required super.query,
    required super.movies,
    required super.currentPage,
    required super.totalPages,
    required super.totalResults,
    required super.hasMore,
    super.isLoadingMore,
    super.loadMoreError,
  });

  SearchMoviesSuccess copyWith({
    String? query,
    List<Movie>? movies,
    int? currentPage,
    int? totalPages,
    int? totalResults,
    bool? hasMore,
    bool? isLoadingMore,
    String? loadMoreError,
    bool clearLoadMoreError = false,
  }) {
    return SearchMoviesSuccess(
      query: query ?? this.query,
      movies: movies ?? this.movies,
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      totalResults: totalResults ?? this.totalResults,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      loadMoreError:
          clearLoadMoreError ? null : (loadMoreError ?? this.loadMoreError),
    );
  }
}

class SearchMoviesEmpty extends SearchMoviesState {
  const SearchMoviesEmpty({required super.query});
}

class SearchMoviesFailed extends SearchMoviesState {
  const SearchMoviesFailed({
    required super.query,
    super.errorMessage,
  });
}
