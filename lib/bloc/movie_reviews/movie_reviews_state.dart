import 'package:movies_test/model/model.dart';

abstract class MovieReviewsState {
  final List<MovieReview> reviews;
  final int currentPage;
  final int totalPages;
  final int totalResults;
  final bool hasMore;
  final bool isLoadingMore;
  final String? loadMoreError;
  final String? errorMessage;
  final int movieId;

  const MovieReviewsState({
    this.reviews = const [],
    this.currentPage = 0,
    this.totalPages = 1,
    this.totalResults = 0,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.loadMoreError,
    this.errorMessage,
    this.movieId = 0,
  });
}

class MovieReviewsInit extends MovieReviewsState {
  const MovieReviewsInit();
}

class MovieReviewsLoading extends MovieReviewsState {
  const MovieReviewsLoading({super.movieId});
}

class MovieReviewsSuccess extends MovieReviewsState {
  const MovieReviewsSuccess({
    required super.reviews,
    required super.currentPage,
    required super.totalPages,
    required super.totalResults,
    required super.hasMore,
    required super.movieId,
    super.isLoadingMore,
    super.loadMoreError,
  });

  MovieReviewsSuccess copyWith({
    List<MovieReview>? reviews,
    int? currentPage,
    int? totalPages,
    int? totalResults,
    bool? hasMore,
    bool? isLoadingMore,
    String? loadMoreError,
    bool clearLoadMoreError = false,
    int? movieId,
  }) {
    return MovieReviewsSuccess(
      reviews: reviews ?? this.reviews,
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      totalResults: totalResults ?? this.totalResults,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      loadMoreError:
          clearLoadMoreError ? null : (loadMoreError ?? this.loadMoreError),
      movieId: movieId ?? this.movieId,
    );
  }
}

class MovieReviewsEmpty extends MovieReviewsState {
  const MovieReviewsEmpty({
    super.currentPage = 1,
    super.totalPages = 1,
    super.totalResults = 0,
    super.movieId,
  });
}

class MovieReviewsFailed extends MovieReviewsState {
  const MovieReviewsFailed({
    super.errorMessage,
    super.movieId,
  });
}
