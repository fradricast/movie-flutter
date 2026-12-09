class Endpoints {
  static const String configuration = '/configuration';
  static const String movieGenres = '/genre/movie/list';
  static const String discoverMovies = '/discover/movie';
  static const String searchMovies = '/search/movie';

  static String movieDetail(int movieId) => '/movie/$movieId';
  static String movieReviews(int movieId) => '/movie/$movieId/reviews';
  static String movieVideos(int movieId) => '/movie/$movieId/videos';

  static final Endpoints _instance = Endpoints._internal();

  factory Endpoints() {
    return _instance;
  }

  Endpoints._internal();
}
