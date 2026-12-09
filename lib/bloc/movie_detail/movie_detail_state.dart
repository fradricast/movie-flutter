import 'package:movies_test/model/model.dart';

abstract class MovieDetailState {
  final MovieDetail? detail;
  final List<MovieVideo> youtubeVideos;
  final MovieVideo? primaryTrailer;
  final String? videosError;
  final String? errorMessage;

  const MovieDetailState({
    this.detail,
    this.youtubeVideos = const [],
    this.primaryTrailer,
    this.videosError,
    this.errorMessage,
  });
}

class MovieDetailInit extends MovieDetailState {
  const MovieDetailInit();
}

class MovieDetailLoading extends MovieDetailState {
  const MovieDetailLoading();
}

class MovieDetailSuccess extends MovieDetailState {
  const MovieDetailSuccess({
    required MovieDetail super.detail,
    super.youtubeVideos,
    super.primaryTrailer,
    super.videosError,
  });
}

class MovieDetailFailed extends MovieDetailState {
  const MovieDetailFailed({super.errorMessage});
}
