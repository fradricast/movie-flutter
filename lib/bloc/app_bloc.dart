import 'package:flutter_bloc/flutter_bloc.dart';

import 'bloc.dart';

class AppBloc {
  static final tmdbConfigCubit = TmdbConfigCubit();
  static final genresCubit = GenresCubit();
  static final discoverMoviesCubit = DiscoverMoviesCubit();
  static final movieDetailCubit = MovieDetailCubit();
  static final movieReviewsCubit = MovieReviewsCubit();
  static final searchMoviesCubit = SearchMoviesCubit();

  static final List<BlocProvider> providers = [
    BlocProvider<TmdbConfigCubit>(create: (context) => tmdbConfigCubit),
    BlocProvider<GenresCubit>(create: (context) => genresCubit),
    BlocProvider<DiscoverMoviesCubit>(create: (context) => discoverMoviesCubit),
    BlocProvider<MovieDetailCubit>(create: (context) => movieDetailCubit),
    BlocProvider<MovieReviewsCubit>(create: (context) => movieReviewsCubit),
    BlocProvider<SearchMoviesCubit>(create: (context) => searchMoviesCubit),
  ];

  static void dispose() {
    tmdbConfigCubit.close();
    genresCubit.close();
    discoverMoviesCubit.close();
    movieDetailCubit.close();
    movieReviewsCubit.close();
    searchMoviesCubit.close();
  }

  static final AppBloc _instance = AppBloc._internal();

  factory AppBloc() {
    return _instance;
  }

  AppBloc._internal();
}
