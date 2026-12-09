import 'package:dio/dio.dart';

import '../../config/config.dart';
import '../dio/dio.dart';

class MovieRepositories {
  static DioClient dio = DioClient();

  static void resetDio() {
    dio = DioClient();
  }

  static Future<ApiResponse?> getConfiguration({
    CancelToken? cancelToken,
  }) async {
    try {
      Response response = await dio.get(
        Endpoints.configuration,
        cancelToken: cancelToken,
      );
      return ApiResponse.fromDynamic(response.data);
    } catch (error) {
      if (error is DioException && error.type == DioExceptionType.cancel) {
        return null;
      }
      rethrow;
    }
  }

  static Future<ApiResponse?> getGenres({
    CancelToken? cancelToken,
    String language = 'en-US',
  }) async {
    try {
      Response response = await dio.get(
        Endpoints.movieGenres,
        queryParameters: {'language': language},
        cancelToken: cancelToken,
      );
      return ApiResponse.fromDynamic(response.data);
    } catch (error) {
      if (error is DioException && error.type == DioExceptionType.cancel) {
        return null;
      }
      rethrow;
    }
  }

  static Future<ApiResponse?> discoverMoviesByGenre({
    CancelToken? cancelToken,
    required int genreId,
    int page = 1,
    String sortBy = 'popularity.desc',
    String language = 'en-US',
  }) async {
    try {
      Response response = await dio.get(
        Endpoints.discoverMovies,
        queryParameters: {
          'with_genres': genreId,
          'page': page,
          'sort_by': sortBy,
          'language': language,
          'include_adult': false,
          'include_video': false,
        },
        cancelToken: cancelToken,
      );
      return ApiResponse.fromDynamic(response.data);
    } catch (error) {
      if (error is DioException && error.type == DioExceptionType.cancel) {
        return null;
      }
      rethrow;
    }
  }

  static Future<ApiResponse?> searchMovies({
    CancelToken? cancelToken,
    required String query,
    int page = 1,
    String language = 'en-US',
  }) async {
    try {
      Response response = await dio.get(
        Endpoints.searchMovies,
        queryParameters: {
          'query': query.trim(),
          'page': page,
          'language': language,
          'include_adult': false,
        },
        cancelToken: cancelToken,
      );
      return ApiResponse.fromDynamic(response.data);
    } catch (error) {
      if (error is DioException && error.type == DioExceptionType.cancel) {
        return null;
      }
      rethrow;
    }
  }

  static Future<ApiResponse?> getMovieDetail({
    CancelToken? cancelToken,
    required int movieId,
    String language = 'en-US',
  }) async {
    try {
      Response response = await dio.get(
        Endpoints.movieDetail(movieId),
        queryParameters: {'language': language},
        cancelToken: cancelToken,
      );
      return ApiResponse.fromDynamic(response.data);
    } catch (error) {
      if (error is DioException && error.type == DioExceptionType.cancel) {
        return null;
      }
      rethrow;
    }
  }

  static Future<ApiResponse?> getMovieReviews({
    CancelToken? cancelToken,
    required int movieId,
    int page = 1,
    String language = 'en-US',
  }) async {
    try {
      Response response = await dio.get(
        Endpoints.movieReviews(movieId),
        queryParameters: {
          'page': page,
          'language': language,
        },
        cancelToken: cancelToken,
      );
      return ApiResponse.fromDynamic(response.data);
    } catch (error) {
      if (error is DioException && error.type == DioExceptionType.cancel) {
        return null;
      }
      rethrow;
    }
  }

  static Future<ApiResponse?> getMovieVideos({
    CancelToken? cancelToken,
    required int movieId,
    String language = 'en-US',
  }) async {
    try {
      Response response = await dio.get(
        Endpoints.movieVideos(movieId),
        queryParameters: {'language': language},
        cancelToken: cancelToken,
      );
      return ApiResponse.fromDynamic(response.data);
    } catch (error) {
      if (error is DioException && error.type == DioExceptionType.cancel) {
        return null;
      }
      rethrow;
    }
  }
}
