import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movies_test/api/api.dart';
import 'package:movies_test/model/model.dart';
import 'package:movies_test/utilities/api_error_handler.dart';

import 'movie_reviews_state.dart';

class MovieReviewsCubit extends Cubit<MovieReviewsState> {
  CancelToken? _cancelToken;
  int _requestGeneration = 0;

  MovieReviewsCubit() : super(const MovieReviewsInit());

  Future<void> onGetMovieReviews(int movieId) async {
    final generation = ++_requestGeneration;
    emit(MovieReviewsLoading(movieId: movieId));
    await _fetchFirstPage(movieId, generation);
  }

  Future<void> onRefreshReviews() async {
    if (state.movieId <= 0) return;
    final generation = ++_requestGeneration;
    await _fetchFirstPage(state.movieId, generation);
  }

  Future<void> onLoadMoreReviews() async {
    final current = state;
    if (current is! MovieReviewsSuccess ||
        current.isLoadingMore ||
        !current.hasMore) {
      return;
    }

    final generation = _requestGeneration;
    final nextPage = current.currentPage + 1;
    emit(current.copyWith(isLoadingMore: true, clearLoadMoreError: true));

    final token = CancelToken();
    _cancelToken = token;

    try {
      final apiResponse = await MovieRepositories.getMovieReviews(
        cancelToken: token,
        movieId: current.movieId,
        page: nextPage,
      );
      if (apiResponse == null || generation != _requestGeneration || isClosed) {
        return;
      }
      if (!apiResponse.success) {
        emit(current.copyWith(
          isLoadingMore: false,
          loadMoreError: apiResponse.message.isNotEmpty
              ? apiResponse.message
              : 'Failed to load more reviews.',
        ));
        return;
      }
      if (apiResponse.data is! Map<String, dynamic>) {
        throw const FormatException('Unexpected movie reviews payload.');
      }

      final response = PaginatedResponse.fromJson(
        apiResponse.data as Map<String, dynamic>,
        MovieReview.fromJson,
      );

      final existingIds = current.reviews.map((r) => r.id).toSet();
      final merged = [
        ...current.reviews,
        ...response.results.where((r) => !existingIds.contains(r.id)),
      ];

      emit(current.copyWith(
        reviews: merged,
        currentPage: response.page,
        totalPages: response.totalPages,
        totalResults: response.totalResults,
        hasMore: response.hasMore,
        isLoadingMore: false,
        clearLoadMoreError: true,
      ));
    } catch (error) {
      if (generation != _requestGeneration || isClosed) return;
      emit(current.copyWith(
        isLoadingMore: false,
        loadMoreError: ApiErrorHandler.getMessage(error),
      ));
    }
  }

  Future<void> _fetchFirstPage(int movieId, int generation) async {
    _cancelToken?.cancel('Superseded by newer reviews request');
    final token = CancelToken();
    _cancelToken = token;

    try {
      final apiResponse = await MovieRepositories.getMovieReviews(
        cancelToken: token,
        movieId: movieId,
        page: 1,
      );
      if (apiResponse == null || generation != _requestGeneration || isClosed) {
        return;
      }
      if (!apiResponse.success) {
        emit(MovieReviewsFailed(
          errorMessage: apiResponse.message.isNotEmpty
              ? apiResponse.message
              : 'Failed to load reviews.',
          movieId: movieId,
        ));
        return;
      }
      if (apiResponse.data is! Map<String, dynamic>) {
        throw const FormatException('Unexpected movie reviews payload.');
      }

      final response = PaginatedResponse.fromJson(
        apiResponse.data as Map<String, dynamic>,
        MovieReview.fromJson,
      );

      if (response.results.isEmpty) {
        emit(MovieReviewsEmpty(
          currentPage: response.page,
          totalPages: response.totalPages,
          totalResults: response.totalResults,
          movieId: movieId,
        ));
      } else {
        emit(MovieReviewsSuccess(
          reviews: response.results,
          currentPage: response.page,
          totalPages: response.totalPages,
          totalResults: response.totalResults,
          hasMore: response.hasMore,
          movieId: movieId,
        ));
      }
    } catch (error) {
      if (generation != _requestGeneration || isClosed) return;
      emit(MovieReviewsFailed(
        errorMessage: ApiErrorHandler.getMessage(error),
        movieId: movieId,
      ));
    }
  }

  @override
  Future<void> close() {
    _cancelToken?.cancel('Cubit closed');
    return super.close();
  }
}
