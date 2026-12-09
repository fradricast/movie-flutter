import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movies_test/api/api.dart';
import 'package:movies_test/model/model.dart';
import 'package:movies_test/utilities/api_error_handler.dart';

import 'movie_detail_state.dart';

class MovieDetailCubit extends Cubit<MovieDetailState> {
  CancelToken? _cancelToken;
  int _requestGeneration = 0;

  MovieDetailCubit() : super(const MovieDetailInit());

  Future<void> onGetMovieDetail(int movieId) async {
    _cancelToken?.cancel('Superseded by newer movie detail request');
    final token = CancelToken();
    _cancelToken = token;
    final generation = ++_requestGeneration;

    emit(const MovieDetailLoading());

    try {
      final detailFuture = MovieRepositories.getMovieDetail(
        cancelToken: token,
        movieId: movieId,
      );
      final videosFuture = _loadVideosSafely(movieId, token);

      final detailResponse = await detailFuture;
      final videosResult = await videosFuture;
      if (detailResponse == null ||
          generation != _requestGeneration ||
          isClosed) {
        return;
      }

      if (!detailResponse.success) {
        emit(MovieDetailFailed(
          errorMessage: detailResponse.message.isNotEmpty
              ? detailResponse.message
              : 'Failed to load movie detail.',
        ));
        return;
      }

      if (detailResponse.data is! Map<String, dynamic>) {
        throw const FormatException('Unexpected movie detail payload.');
      }

      final detail = MovieDetail.fromJson(
        detailResponse.data as Map<String, dynamic>,
      );
      final ytVideos = _sortYoutubeVideos(videosResult.videos);
      final primaryTrailer = MovieVideo.selectPrimaryTrailer(ytVideos);

      emit(MovieDetailSuccess(
        detail: detail,
        youtubeVideos: ytVideos,
        primaryTrailer: primaryTrailer,
        videosError: videosResult.error,
      ));
    } catch (error) {
      if (generation != _requestGeneration || isClosed) return;
      emit(MovieDetailFailed(
        errorMessage: ApiErrorHandler.getMessage(error),
      ));
    }
  }

  Future<({List<MovieVideo> videos, String? error})> _loadVideosSafely(
    int movieId,
    CancelToken token,
  ) async {
    try {
      final apiResponse = await MovieRepositories.getMovieVideos(
        cancelToken: token,
        movieId: movieId,
      );
      if (apiResponse == null) {
        return (videos: const <MovieVideo>[], error: null);
      }
      if (!apiResponse.success) {
        return (
          videos: const <MovieVideo>[],
          error: apiResponse.message.isNotEmpty
              ? apiResponse.message
              : 'Failed to load videos.',
        );
      }
      final data = apiResponse.data;
      if (data is! Map<String, dynamic> || data['results'] is! List) {
        return (videos: const <MovieVideo>[], error: null);
      }
      final videos = (data['results'] as List)
          .whereType<Map<String, dynamic>>()
          .map(MovieVideo.fromJson)
          .toList(growable: false);
      return (videos: videos, error: null);
    } catch (error) {
      return (
        videos: const <MovieVideo>[],
        error: ApiErrorHandler.getMessage(error),
      );
    }
  }

  List<MovieVideo> _sortYoutubeVideos(List<MovieVideo> videos) {
    final yt = videos.where((v) => v.isYoutube).toList(growable: false);
    int rank(MovieVideo v) {
      if (v.isTrailer && v.official) return 0;
      if (v.isTrailer) return 1;
      if (v.isTeaser && v.official) return 2;
      if (v.isTeaser) return 3;
      return 4;
    }

    final sorted = List<MovieVideo>.from(yt)
      ..sort((a, b) => rank(a).compareTo(rank(b)));
    return sorted;
  }

  @override
  Future<void> close() {
    _cancelToken?.cancel('Cubit closed');
    return super.close();
  }
}
