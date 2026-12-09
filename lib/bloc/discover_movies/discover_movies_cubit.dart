import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movies_test/api/api.dart';
import 'package:movies_test/model/model.dart';
import 'package:movies_test/utilities/api_error_handler.dart';

import 'discover_movies_state.dart';

class DiscoverMoviesCubit extends Cubit<DiscoverMoviesState> {
  CancelToken? _cancelToken;
  int _requestGeneration = 0;

  DiscoverMoviesCubit() : super(const DiscoverMoviesInit());

  Future<void> onGetDiscoverMovies({
    required int genreId,
    MovieSortOption sortOption = MovieSortOption.popularity,
  }) async {
    final generation = ++_requestGeneration;
    emit(DiscoverMoviesLoading(
      genreId: genreId,
      sortOption: sortOption,
    ));

    await _fetchFirstPage(
      genreId: genreId,
      sortOption: sortOption,
      generation: generation,
    );
  }

  Future<void> onRefreshMovies() async {
    if (state.genreId <= 0) return;
    final generation = ++_requestGeneration;
    await _fetchFirstPage(
      genreId: state.genreId,
      sortOption: state.sortOption,
      generation: generation,
    );
  }

  Future<void> onChangeSortOption(MovieSortOption sortOption) async {
    if (sortOption == state.sortOption && state is DiscoverMoviesSuccess) {
      return;
    }
    final generation = ++_requestGeneration;
    emit(DiscoverMoviesLoading(
      genreId: state.genreId,
      sortOption: sortOption,
    ));

    await _fetchFirstPage(
      genreId: state.genreId,
      sortOption: sortOption,
      generation: generation,
    );
  }

  Future<void> onLoadMoreMovies() async {
    final current = state;
    if (current is! DiscoverMoviesSuccess ||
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
      final apiResponse = await MovieRepositories.discoverMoviesByGenre(
        cancelToken: token,
        genreId: current.genreId,
        page: nextPage,
        sortBy: current.sortOption.apiValue,
      );
      if (apiResponse == null || generation != _requestGeneration || isClosed) {
        return;
      }
      if (!apiResponse.success) {
        emit(current.copyWith(
          isLoadingMore: false,
          loadMoreError: apiResponse.message.isNotEmpty
              ? apiResponse.message
              : 'Failed to load more movies.',
        ));
        return;
      }
      if (apiResponse.data is! Map<String, dynamic>) {
        throw const FormatException('Unexpected discover movies payload.');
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

  Future<void> _fetchFirstPage({
    required int genreId,
    required MovieSortOption sortOption,
    required int generation,
  }) async {
    _cancelToken?.cancel('Superseded by newer discover request');
    final token = CancelToken();
    _cancelToken = token;

    try {
      final apiResponse = await MovieRepositories.discoverMoviesByGenre(
        cancelToken: token,
        genreId: genreId,
        page: 1,
        sortBy: sortOption.apiValue,
      );
      if (apiResponse == null || generation != _requestGeneration || isClosed) {
        return;
      }
      if (!apiResponse.success) {
        emit(DiscoverMoviesFailed(
          errorMessage: apiResponse.message.isNotEmpty
              ? apiResponse.message
              : 'Failed to load movies.',
          sortOption: sortOption,
          genreId: genreId,
        ));
        return;
      }
      if (apiResponse.data is! Map<String, dynamic>) {
        throw const FormatException('Unexpected discover movies payload.');
      }

      final response = PaginatedResponse.fromJson(
        apiResponse.data as Map<String, dynamic>,
        Movie.fromJson,
      );

      if (response.results.isEmpty) {
        emit(DiscoverMoviesEmpty(
          currentPage: response.page,
          totalPages: response.totalPages,
          totalResults: response.totalResults,
          sortOption: sortOption,
          genreId: genreId,
        ));
      } else {
        emit(DiscoverMoviesSuccess(
          movies: response.results,
          currentPage: response.page,
          totalPages: response.totalPages,
          totalResults: response.totalResults,
          hasMore: response.hasMore,
          sortOption: sortOption,
          genreId: genreId,
        ));
      }
    } catch (error) {
      if (generation != _requestGeneration || isClosed) return;
      emit(DiscoverMoviesFailed(
        errorMessage: ApiErrorHandler.getMessage(error),
        sortOption: sortOption,
        genreId: genreId,
      ));
    }
  }

  @override
  Future<void> close() {
    _cancelToken?.cancel('Cubit closed');
    return super.close();
  }
}
