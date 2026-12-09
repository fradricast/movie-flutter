import 'package:movies_test/model/model.dart';

abstract class GenresState {
  final List<Genre> genres;
  final String? errorMessage;

  const GenresState({
    this.genres = const [],
    this.errorMessage,
  });
}

class GenresInit extends GenresState {
  const GenresInit();
}

class GenresLoading extends GenresState {
  const GenresLoading({super.genres});
}

class GenresSuccess extends GenresState {
  const GenresSuccess({required super.genres});
}

class GenresEmpty extends GenresState {
  const GenresEmpty();
}

class GenresFailed extends GenresState {
  const GenresFailed({super.genres, super.errorMessage});
}
