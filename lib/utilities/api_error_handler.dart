import 'dart:io';

import 'package:dio/dio.dart';
import 'utilities.dart';

class ApiErrorHandler {
  static String getMessage(Object? error) {
    String errorDescription = "";
    try {
      if (error is ApiConfigurationException) {
        errorDescription = error.message;
      } else if (error is DioException) {
        switch (error.type) {
          case DioExceptionType.cancel:
            errorDescription = "Request cancelled. Please try again later.";
            break;
          case DioExceptionType.connectionTimeout:
            errorDescription =
                "Request timed out. Please check your internet connection and try again.";
            break;
          case DioExceptionType.receiveTimeout:
            errorDescription = "Server response timed out. Please try again later.";
            break;
          case DioExceptionType.badResponse:
            errorDescription = _parseBadResponse(error);
            break;
          case DioExceptionType.sendTimeout:
            errorDescription = "Server did not respond. Please try again later.";
            break;
          case DioExceptionType.badCertificate:
            errorDescription = "Server SSL certificate error. Please contact support.";
            break;
          case DioExceptionType.connectionError:
            errorDescription = "Could not connect to the server. Please try again later.";
            break;
          case DioExceptionType.transformTimeout:
            errorDescription = "Server response took too long to process. Please try again later.";
            break;
          case DioExceptionType.unknown:
            errorDescription = "Something went wrong. Please try again later.";

            if (error.error is ApiConfigurationException) {
              errorDescription = (error.error as ApiConfigurationException).message;
            } else if (error.error is BadResponse) {
              errorDescription =
                  (error.error as BadResponse).message ?? errorDescription;
            } else if (error.error is FormatException) {
              errorDescription = "FormatException: Invalid data received. Please contact support.";
            } else if (error.error is TypeError) {
              errorDescription = "TypeError: Invalid data received. Please contact support.";
            } else if (error.error is SocketException) {
              errorDescription =
                  "Unable to connect to the network. Please check your internet connection and try again.";
            }
            break;
        }
      } else if (error is FormatException) {
        errorDescription = "FormatException: Invalid data received. Please contact support.";
      } else if (error is TypeError) {
        errorDescription = "TypeError: Invalid data received. Please contact support.";
      } else if (error is SocketException) {
        errorDescription = "Unable to connect to the network. Please check your internet connection and try again.";
      } else if (error is BadResponse) {
        errorDescription = error.message ?? "Bad Response";
      } else {
        errorDescription = "Unexpected error occurred. Please contact support.";
      }
    } catch (e) {
      errorDescription = "Unexpected error occurred. Please contact support.";
    }
    AppLog.log('ERROR ${error.runtimeType}', error);
    return errorDescription;
  }

  static String _parseBadResponse(DioException error) {
    final statusCode = error.response?.statusCode;
    final data = error.response?.data;

    try {
      if (data is Map<String, dynamic>) {
        final errorResponse = BadResponse.fromJson(data);
        final msg = errorResponse.message?.trim();
        if (msg != null && msg.isNotEmpty) {
          if (statusCode == 401) {
            return 'TMDB authentication failed (401): $msg';
          }
          return msg;
        }
      }
    } catch (_) {}

    switch (statusCode) {
      case 401:
        return 'TMDB API token is missing or invalid. Add your TMDB Read Access Token or API key in .env and regenerate env.g.dart.';
      case 404:
        return 'Requested movie or resource was not found.';
      case 429:
        return 'Too many requests to TMDB. Please wait a moment and try again.';
      default:
        if (statusCode != null) {
          return 'Server error ($statusCode). Please try again later.';
        }
        return 'Bad Response';
    }
  }
}
