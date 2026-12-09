import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movies_test/api/api.dart';
import 'package:movies_test/model/model.dart';
import 'package:movies_test/utilities/api_error_handler.dart';

import 'genres_state.dart';

class GenresCubit extends Cubit<GenresState> {
  CancelToken? _cancelToken;

  GenresCubit() : super(const GenresInit());

  Future<void> onGetGenres() async {
    emit(GenresLoading(genres: state.genres));
    await _fetchGenres();
  }

  Future<void> onRefreshGenres() async {
    await _fetchGenres();
  }

  Future<void> _fetchGenres() async {
    _cancelToken?.cancel('Superseded by newer genres request');
    final token = CancelToken();
    _cancelToken = token;

    try {
      final apiResponse = await MovieRepositories.getGenres(cancelToken: token);
      if (apiResponse == null || isClosed) return;

      if (!apiResponse.success) {
        emit(GenresFailed(
          genres: state.genres,
          errorMessage: apiResponse.message.isNotEmpty
              ? apiResponse.message
              : 'Failed to load genres.',
        ));
        return;
      }

      final data = apiResponse.data;
      if (data is! Map<String, dynamic> || data['genres'] is! List) {
        throw const FormatException('Missing genres list in response.');
      }

      final genres = (data['genres'] as List)
          .whereType<Map<String, dynamic>>()
          .map(Genre.fromJson)
          .toList(growable: false);

      if (genres.isEmpty) {
        emit(const GenresEmpty());
      } else {
        emit(GenresSuccess(genres: genres));
      }
    } catch (error) {
      if (isClosed) return;
      emit(GenresFailed(
        genres: state.genres,
        errorMessage: ApiErrorHandler.getMessage(error),
      ));
    }
  }

  @override
  Future<void> close() {
    _cancelToken?.cancel('Cubit closed');
    return super.close();
  }
}
