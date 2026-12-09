import 'package:flutter/material.dart';
import 'package:movies_test/model/genre.dart';
import 'package:movies_test/screen/screen.dart';
import 'package:movies_test/utilities/color.dart';

class Routes {
  static const String splashScreen = '/';
  static const String homeScreen = '/home';
  static const String discoverMoviesScreen = '/discover-movies';
  static const String movieDetailScreen = '/movie-detail';
  static const String searchScreen = '/search';
  static const String trailerScreen = '/trailer';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splashScreen:
        return _fadeFromBehindRoute(const SplashScreen(), settings);

      case homeScreen:
        return _fadeFromBehindRoute(const GenresScreen(), settings);

      case discoverMoviesScreen:
        final args = settings.arguments;
        Genre? genre;
        if (args is Genre) {
          genre = args;
        } else if (args is Map<String, dynamic> && args['genre'] is Genre) {
          genre = args['genre'] as Genre;
        }
        if (genre == null) {
          return _notFoundRoute(
            settings,
            message: 'Genre parameter is missing.',
          );
        }
        return _premiumRoute(DiscoverMoviesScreen(genre: genre), settings);

      case movieDetailScreen:
        final args = settings.arguments;
        if (args is MovieDetailArgs) {
          return _premiumRoute(
            MovieDetailScreen(
              movieId: args.movieId,
              initialMovie: args.initialMovie,
              heroTag: args.heroTag,
            ),
            settings,
          );
        } else if (args is Map<String, dynamic>) {
          final rawId = args['movieId'];
          final movieId = rawId is int
              ? rawId
              : int.tryParse(rawId?.toString() ?? '') ?? 0;
          if (movieId > 0) {
            return _premiumRoute(
              MovieDetailScreen(movieId: movieId),
              settings,
            );
          }
        }
        return _notFoundRoute(
          settings,
          message: 'Movie identifier is missing.',
        );

      case searchScreen:
        return _slideUpRoute(const SearchScreen(), settings);

      case trailerScreen:
        final args = settings.arguments;
        if (args is TrailerScreenArgs) {
          return _slideUpRoute(
            TrailerScreen(
              videoKey: args.initialVideoKey,
              movieTitle: args.movieTitle,
              videos: args.videos,
            ),
            settings,
          );
        }
        final videoKey = args is String ? args : '';
        return _slideUpRoute(
          TrailerScreen(videoKey: videoKey),
          settings,
        );

      default:
        return _notFoundRoute(
          settings,
          message: 'Route "${settings.name}" was not found.',
        );
    }
  }

  static Route<dynamic> _notFoundRoute(
    RouteSettings settings, {
    required String message,
  }) {
    return MaterialPageRoute(
      settings: settings,
      builder: (_) => Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ),
        ),
      ),
    );
  }

  static Route<T> _premiumRoute<T>(Widget page, RouteSettings settings) {
    return PageRouteBuilder<T>(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionDuration: const Duration(milliseconds: 380),
      reverseTransitionDuration: const Duration(milliseconds: 280),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const curve = Curves.easeOutCubic;
        final fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
          CurvedAnimation(parent: animation, curve: curve),
        );
        final scaleAnimation = Tween<double>(begin: 0.96, end: 1.0).animate(
          CurvedAnimation(parent: animation, curve: curve),
        );
        return FadeTransition(
          opacity: fadeAnimation,
          child: ScaleTransition(scale: scaleAnimation, child: child),
        );
      },
    );
  }

  static Route<T> _fadeFromBehindRoute<T>(Widget page, RouteSettings settings) {
    return PageRouteBuilder<T>(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionDuration: const Duration(milliseconds: 450),
      reverseTransitionDuration: const Duration(milliseconds: 350),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const curve = Curves.easeOutQuart;
        final fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
          CurvedAnimation(parent: animation, curve: curve),
        );
        final scaleAnimation = Tween<double>(begin: 0.88, end: 1.0).animate(
          CurvedAnimation(parent: animation, curve: curve),
        );
        return FadeTransition(
          opacity: fadeAnimation,
          child: ScaleTransition(scale: scaleAnimation, child: child),
        );
      },
    );
  }

  static Route<T> _slideUpRoute<T>(Widget page, RouteSettings settings) {
    return PageRouteBuilder<T>(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionDuration: const Duration(milliseconds: 350),
      reverseTransitionDuration: const Duration(milliseconds: 250),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const curve = Curves.easeOutCubic;
        final slideAnimation = Tween<Offset>(
          begin: const Offset(0.0, 0.08),
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: animation, curve: curve));
        final fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
          CurvedAnimation(parent: animation, curve: curve),
        );
        return FadeTransition(
          opacity: fadeAnimation,
          child: SlideTransition(position: slideAnimation, child: child),
        );
      },
    );
  }
}
