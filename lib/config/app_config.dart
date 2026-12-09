import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../api/env/env.dart';

class AppConfig {
  static const String appName = "Movies Test";

  static String get baseUrl => Env.baseUrl;

  static const String _envDefineToken = String.fromEnvironment('TMDB_ACCESS_TOKEN');

  static String get tmdbAccessToken => _envDefineToken.isNotEmpty ? _envDefineToken : Env.tmdbAccessToken;

  static bool get isApiKeyConfigured {
    final token = tmdbAccessToken.trim();
    return token.isNotEmpty && token != 'YOUR_TMDB_READ_ACCESS_TOKEN';
  }

  static bool get isBearerToken => tmdbAccessToken.trim().contains('.');

  static const int appVersionMajor = 1;
  static const int appVersionMinor = 0;
  static const int appVersionPatch = 0;
  static const int appsVersion = appVersionMajor * 1000 + appVersionMinor * 100 + appVersionPatch;

  static final String os = kIsWeb
      ? 'WEB'
      : Platform.isAndroid
      ? 'ANDROID'
      : Platform.isIOS
      ? 'IOS'
      : 'OTHER';

  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  static final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();
}
