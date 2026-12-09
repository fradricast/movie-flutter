import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movies_test/api/api.dart';
import 'package:movies_test/model/model.dart';
import 'package:movies_test/utilities/api_error_handler.dart';

import 'search_movies_state.dart';

class SearchMoviesCubit extends Cubit<SearchMoviesState> {
  final Duration _debounceDuration;
  Timer? _debounceTimer;
  CancelToken? _cancelToken;
  int _requestGeneration = 0;

  SearchMoviesCubit({
    Duration debounceDuration = const Duration(milliseconds: 350),
  })  : _debounceDuration = debounceDuration,
        super(const SearchMoviesInit());

  void onQueryChanged(String query) {
    _debounceTimer?.cancel();
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      _cancelToken?.cancel('Search cleared');
      ++_requestGeneration;
      emit(const SearchMoviesInit());
      return;
    }

    _debounceTimer = Timer(_debounceDuration, () {
      _executeSearch(trimmed);
    });
  }

  Future<void> onRetrySearch() async {
    final trimmed = state.query.trim();
    if (trimmed.isEmpty) return;
    await _executeSearch(trimmed);
  }

  void onClearSearch() {
    _debounceTimer?.cancel();
    _cancelToken?.cancel('Search cleared');
    ++_requestGeneration;
    emit(const SearchMoviesInit());
  }

  Future<void> onLoadMoreSearch() async {
    final current = state;
    if (current is! SearchMoviesSuccess ||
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
      final apiResponse = await MovieRepositories.searchMovies(
        cancelToken: token,
        query: current.query,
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
              : 'Failed to load more results.',
        ));
        return;
      }
      if (apiResponse.data is! Map<String, dynamic>) {
        throw const FormatException('Unexpected search movies payload.');
      }

      final response = PaginatedResponse.fromJson(
        apiResponse.data as Map<String, dynamic>,
        Movie.fromJson,
      );

      final existingIds = current.movies.map((m) => m.id).toSet();
      final merged = [
        ...current.movies,
        ...response.results.where((m) => !existingIds.contains(m.id)),
      ];

      emit(current.copyWith(
        movies: merged,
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

  Future<void> _executeSearch(String query) async {
    _cancelToken?.cancel('Superseded by newer search query');
    final token = CancelToken();
    _cancelToken = token;
    final generation = ++_requestGeneration;

    emit(SearchMoviesLoading(query: query));

    try {
      final apiResponse = await MovieRepositories.searchMovies(
        cancelToken: token,
        query: query,
        page: 1,
      );
      if (apiResponse == null || generation != _requestGeneration || isClosed) {
        return;
      }
      if (!apiResponse.success) {
        emit(SearchMoviesFailed(
          query: query,
          errorMessage: apiResponse.message.isNotEmpty
              ? apiResponse.message
              : 'Search failed.',
        ));
        return;
      }
      if (apiResponse.data is! Map<String, dynamic>) {
        throw const FormatException('Unexpected search movies payload.');
      }

      final response = PaginatedResponse.fromJson(
        apiResponse.data as Map<String, dynamic>,
        Movie.fromJson,
      );

      if (response.results.isEmpty) {
        emit(SearchMoviesEmpty(query: query));
      } else {
        emit(SearchMoviesSuccess(
          query: query,
          movies: response.results,
          currentPage: response.page,
          totalPages: response.totalPages,
          totalResults: response.totalResults,
          hasMore: response.hasMore,
        ));
      }
    } catch (error) {
      if (generation != _requestGeneration || isClosed) return;
      emit(SearchMoviesFailed(
        query: query,
        errorMessage: ApiErrorHandler.getMessage(error),
      ));
    }
  }

  @override
  Future<void> close() {
    _debounceTimer?.cancel();
    _cancelToken?.cancel('Cubit closed');
    return super.close();
  }
}
